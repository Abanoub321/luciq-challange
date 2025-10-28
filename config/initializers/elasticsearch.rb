# frozen_string_literal: true

require "elasticsearch"
require "elasticsearch/model"

Elasticsearch::Model.client = Elasticsearch::Client.new(
  url: ENV.fetch("ELASTICSEARCH_URL", "http://localhost:9200"),
  transport_options: { request: { timeout: 5 } }
)

