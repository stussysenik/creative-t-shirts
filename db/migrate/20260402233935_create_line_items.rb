class CreateLineItems < ActiveRecord::Migration[8.1]
  def change
    create_table :line_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :variant, null: false, foreign_key: true
      t.string :product_title
      t.string :variant_description
      t.integer :quantity
      t.integer :price_cents

      t.timestamps
    end
  end
end
