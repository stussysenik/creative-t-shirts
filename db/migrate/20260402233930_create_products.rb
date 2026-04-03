class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :title
      t.string :slug
      t.text :description
      t.string :tagline
      t.integer :base_price_cents
      t.string :printify_product_id
      t.string :printify_blueprint_id
      t.integer :status
      t.boolean :featured

      t.timestamps
    end
    add_index :products, :slug, unique: true
  end
end
