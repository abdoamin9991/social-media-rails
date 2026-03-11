class CreateConversations < ActiveRecord::Migration[7.2]
  def change
    create_table :conversations do |t|
      t.references :group, null: true, foreign_key: true

      t.timestamps
    end
  end
end
