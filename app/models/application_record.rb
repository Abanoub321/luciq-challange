class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  before_create :assign_uuid_if_needed

  private

  def assign_uuid_if_needed
    # Only assign UUIDs for models whose primary key column `id` is a string
    id_column = self.class.columns_hash['id']
    return unless id_column && id_column.type == :string

    self.id ||= SecureRandom.uuid
  end
end
