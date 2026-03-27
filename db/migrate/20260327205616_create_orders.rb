class CreateOrders < ActiveRecord::Migration[7.2]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :total_price, null: false, precision: 10, scale: 2
      t.integer :status, null: false, default: 0
      t.text :shipping_address, null: false
      t.string :tracking_number, null: false

      t.timestamps
    end
  end
end
