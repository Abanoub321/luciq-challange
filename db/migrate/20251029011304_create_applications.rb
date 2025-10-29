class CreateApplications < ActiveRecord::Migration[8.1]
  def change
    create_table :applications, id: :string, limit: 36 do |t|
      t.string :name, null: false, limit: 255
      t.integer :chats_count, null: false, default: 0

      t.timestamps
    end
    
    add_index :applications, :name
  end
end
