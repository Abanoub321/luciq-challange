class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages, id: :string, limit: 36 do |t|
      t.references :chat, null: false, foreign_key: { on_delete: :cascade }, type: :string, index: false
      t.integer :number, null: false
      t.text :body, null: false

      t.timestamps
    end
    
    # Unique constraint: no two messages in the same chat can have the same number
    add_index :messages, [:chat_id, :number], unique: true, name: 'index_messages_on_chat_and_number'
    # Index for efficient queries by chat
    add_index :messages, :chat_id
    # Index for full-text search on body (we'll use Elasticsearch, but this helps with DB queries too)
    add_index :messages, :body, type: :fulltext
  end
end
