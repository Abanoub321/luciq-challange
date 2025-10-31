# Rails Chat System (API-only)

High-throughput chat backend built with Rails 8.1 and Ruby 3.4.7. Features:
- Applications (UUID ids), Chats (per-application incremental numbers), Messages (per-chat incremental numbers)
- Async persistence with Sidekiq; request path avoids direct DB writes
- Idempotent create endpoints (Idempotency-Key)
- Redis counters for numbering and eventual counts; periodic sync and hourly reconcile
- Elasticsearch-powered message search with fallback to SQL
- Containerized stack (Rails API, Sidekiq, MySQL, Redis, Elasticsearch)

## Stack

- Ruby 3.4.7, Rails 8.1 (API-only)
- MySQL 8 (primary datastore)
- Redis 7 (counters, idempotency, Sidekiq)
- Sidekiq 8 (background jobs)
- Elasticsearch 8 (message search)

## Project layout (key files)

- app/models: `application.rb`, `chat.rb`, `message.rb`
- app/controllers/api/v1: `applications_controller.rb`, `chats_controller.rb`, `messages_controller.rb`
- app/jobs: `persist_chat_job.rb`, `persist_message_job.rb`, `sync_counts_job.rb`, `reconcile_counts_job.rb`, `message_indexer_job.rb`, `message_deleter_job.rb`
- app/serializers: `application_serializer.rb`, `chat_serializer.rb`, `message_serializer.rb`, `search_result_serializer.rb`
- app/services: `redis_keys.rb`, `idempotency.rb`
- config/initializers: `redis.rb`, `sidekiq.rb`, `elasticsearch.rb`, `periodic_jobs.rb`
- docker-compose.yml (full stack)

## Data model

- Applications: id (UUID), name, chats_count
- Chats: id (UUID), application_id (UUID), number (unique per application), messages_count
- Messages: id (UUID), chat_id (UUID), number (unique per chat), body

Indices ensure optimal reads:
- applications(name), chats(application_id, number unique), messages(chat_id, number unique)

## Numbering and concurrency

- Redis atomic counters assign chat numbers per application and message numbers per chat
- Create endpoints return 202 Accepted with assigned number immediately
- Background jobs persist to MySQL; unique indexes handle races safely
- Idempotency-Key header deduplicates retried requests (stored in Redis with TTL)

## Counters

- Redis deltas track `applications.chats_count` and `chats.messages_count`
- SyncCountsJob (every 5m) flushes Redis deltas into MySQL
- ReconcileCountsJob (hourly) recomputes accurate counts from DB

## Search

- Messages indexed to Elasticsearch on create/update; deleted on destroy
- Search endpoint filters by application and chat, and matches body with fuzziness
- Fallback to SQL LIKE if ES is unavailable

## API

Base path: `/api/v1`

Applications
- POST `/applications` { application: { name } } → 201 { id, name, chats_count, timestamps }
- GET `/applications` → 200 [ ... ]
- GET `/applications/:id` → 200 { ... }
- PUT `/applications/:id` { application: { name } } → 200 { ... }

Chats
- POST `/applications/:application_id/chats` [Idempotency-Key optional] → 202 { number }
- GET `/applications/:application_id/chats` → 200 [ { id, number, messages_count, timestamps } ]

Messages
- POST `/applications/:application_id/chats/:chat_id/messages` { message: { body } } [Idempotency-Key optional] → 202 { number }
- GET `/applications/:application_id/chats/:chat_id/messages` → 200 [ { id, number, body, timestamps } ]
- GET `/applications/:application_id/chats/:chat_id/messages/search?q=term` → 200 { data: { query, total, hits: [...] } }

Notes
- Create endpoints return 202 since persistence is async
- Use List endpoints to retrieve full resources (UUIDs) after receiving numbers

## Running with Docker Compose

Prerequisites: Docker Desktop 4.x

1. Environment

```
cp .env.example .env
```

2. Start the full stack (Rails API, Sidekiq, MySQL, Redis, Elasticsearch)

```
docker compose up --build
```

Services
- App: http://localhost:3000 (health: /up)
- MySQL: localhost:3306 (root / password from .env)
- Redis: localhost:6379
- Elasticsearch: http://localhost:9200

## Common operations

Migrations
```
docker compose exec app bin/rails db:migrate
```

Elasticsearch setup (create index + import messages)
```
docker compose exec app bin/rails elasticsearch:setup
```

Restart Sidekiq worker after job/model code changes
```
docker compose restart worker
```

## Idempotency

- Send `Idempotency-Key` header on create requests
- The first request stores the response `{ number }` in Redis; retries with the same key receive the same payload

## Postman

Import `postman_collection.json`. It contains all endpoints with examples and optional Idempotency-Key header. Variables for `base_url`, `application_id`, `chat_id`, `message_id` are pre-defined.

---

## Environment variables

| Name | Default | Description |
|---|---|---|
| DB_HOST | 127.0.0.1 / `db` in compose | MySQL host |
| DB_USERNAME | root | MySQL user |
| DB_PASSWORD | password | MySQL password |
| DB_NAME_DEVELOPMENT | rail_backend_app_development | Database name (dev) |
| REDIS_URL | redis://localhost:6379/0 (or `redis` in compose) | Redis connection |
| ELASTICSEARCH_URL | http://localhost:9200 (or `elasticsearch` in compose) | ES connection |
| CORS_ORIGINS | * | Allowed origins for CORS |
| SIDEKIQ_CONCURRENCY | 5 | Worker threads |
| IDEMPOTENCY_TTL_SECONDS | 3600 | Idempotency payload TTL in seconds |

## Request/response examples

Create application
```
POST /api/v1/applications
{ "application": { "name": "My Chat App" } }

201
{ "data": { "id": "<uuid>", "name": "My Chat App", "chats_count": 0, "created_at": "...", "updated_at": "..." } }
```

Create chat (idempotent, async)
```
POST /api/v1/applications/<app_id>/chats
Headers: Idempotency-Key: <some-unique-key>

202
{ "data": { "number": 1 } }
```

Create message (idempotent, async)
```
POST /api/v1/applications/<app_id>/chats/<chat_id>/messages
{ "message": { "body": "Hello dog" } }

202
{ "data": { "number": 1 } }
```

Search messages (Elasticsearch)
```
GET /api/v1/applications/<app_id>/chats/<chat_id>/messages/search?q=hello

200
{ "data": { "query": "hello", "total": 2, "hits": [ { "id": "...", "number": 1, "body": "Hello dog" } ] } }
```

## Error model

Errors are returned as:
```
{ "error": "Message", "api_version": "v1" }
```

Common statuses:
- 400 Bad Request (missing params)
- 404 Not Found (unknown resource)
- 422 Unprocessable Entity (validation)
- 500 Internal Server Error (with safe message in production)

## Idempotency best practices

- Generate a unique `Idempotency-Key` per logical create operation from the client.
- Re-use the same key when retrying after timeouts.
- Do not reuse keys across different payloads.
- TTL governs how long the server remembers the response.

## Operational notes

- Keep the `worker` service running; without it, create requests won’t reach MySQL/ES.
- Counters are eventually consistent; allow brief lag in `*_count` fields.
- Periodic jobs require the Rails process; in compose, the app service enqueues them.

## Development workflow

- Code changes: `docker compose up` (no rebuild). Restart worker for job code: `docker compose restart worker`.
- Gem/Dockerfile changes: `docker compose build app worker && docker compose up -d`.
- Migrations: `docker compose exec app bin/rails db:migrate`.
- ES reindex: `docker compose exec app bin/rails elasticsearch:setup`.

## Security & scalability

- UUID primary keys prevent enumeration.
- Unique composite indexes enforce numbering invariants.
- Redis `INCR` is atomic under high concurrency.
- Background jobs allow horizontal scaling of API nodes and workers.
