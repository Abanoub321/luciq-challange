class CreateChats < ActiveRecord::Migration[8.1]
  def change
    create_table :chats, id: :string, limit: 36 do |t|
      t.references :application, null: false, foreign_key: { on_delete: :cascade }, type: :string, index: false
      t.integer :number, null: false
      t.integer :messages_count, null: false, default: 0

      t.timestamps
    end
    
    # Unique constraint: no two chats in the same application can have the same number
    add_index :chats, [:application_id, :number], unique: true, name: 'index_chats_on_application_and_number'
    # Index for efficient queries by application
    add_index :chats, :application_id
  end
end
