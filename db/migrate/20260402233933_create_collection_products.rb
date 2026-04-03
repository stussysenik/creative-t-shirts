class CreateCollectionProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :collection_products do |t|
      t.references :collection, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :position

      t.timestamps
    end
  end
end
