class Idempotency
  IDEMPOTENCY_TTL_SECONDS = (ENV.fetch("IDEMPOTENCY_TTL_SECONDS", 3600).to_i)

  class << self
    # Returns [stored?, existing_payload]
    def ensure!(header_key:, response_payload:)
      return [true, nil] if header_key.nil? || header_key.strip.empty?

      key = RedisKeys.idempotency_key(header_key)
      stored = REDIS.set(key, response_payload.to_json, nx: true, ex: IDEMPOTENCY_TTL_SECONDS)

      if stored
        [true, nil]
      else
        existing_json = REDIS.get(key)
        [false, (JSON.parse(existing_json) rescue nil)]
      end
    end

    def store!(header_key:, response_payload:)
      return if header_key.nil? || header_key.strip.empty?
      key = RedisKeys.idempotency_key(header_key)
      REDIS.set(key, response_payload.to_json, ex: IDEMPOTENCY_TTL_SECONDS)
    end
  end
end
