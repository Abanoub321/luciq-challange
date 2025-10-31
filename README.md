# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## Running with Docker Compose

Prerequisites: Docker Desktop 4.x

1. Copy environment example and adjust as needed:

```
cp .env.example .env
```

2. Start the full stack (Rails API, Sidekiq, MySQL, Redis, Elasticsearch):

```
docker-compose up --build
```

- App: http://localhost:3000
- Health: http://localhost:3000/up
- MySQL: localhost:3306 (root / password)
- Redis: localhost:6379
- Elasticsearch: http://localhost:9200

Notes:
- On first run, the app container will run DB setup via the Rails entrypoint.
- Sidekiq runs in a separate `worker` service.
- Counts are eventually consistent and synced by periodic jobs.

Troubleshooting:
- If Elasticsearch fails due to memory, increase Docker memory to >= 2GB.
- If you need to reset DB data: `docker volume rm rail-backend-app_db_data` then `docker-compose up --build`.
