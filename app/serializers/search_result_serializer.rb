# frozen_string_literal: true

class SearchResultSerializer < BaseSerializer
  def initialize(query:, total:, hits:)
    @query = query
    @total = total
    @hits = hits
  end

  def as_json
    {
      query: @query,
      total: @total,
      hits: MessageSerializer.serialize_collection(@hits)
    }
  end
end
