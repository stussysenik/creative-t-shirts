class CreateDiscountCodes < ActiveRecord::Migration[8.1]
  def change
    create_table :discount_codes do |t|
      t.string :code
      t.integer :discount_type
      t.integer :discount_value
      t.integer :minimum_order_cents
      t.integer :usage_limit
      t.integer :usage_count
      t.boolean :active
      t.datetime :expires_at

      t.timestamps
    end
    add_index :discount_codes, :code, unique: true
  end
end
