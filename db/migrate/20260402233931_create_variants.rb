class CreateVariants < ActiveRecord::Migration[8.1]
  def change
    create_table :variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string :printify_variant_id
      t.integer :size
      t.string :color
      t.string :color_hex
      t.integer :price_cents
      t.string :sku
      t.boolean :in_stock

      t.timestamps
    end
  end
end
