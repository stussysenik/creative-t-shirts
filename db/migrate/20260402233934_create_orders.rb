class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :order_number
      t.string :email
      t.integer :status
      t.string :stripe_checkout_session_id
      t.string :stripe_payment_intent_id
      t.string :printify_order_id
      t.integer :subtotal_cents
      t.integer :discount_cents
      t.integer :shipping_cents
      t.integer :total_cents

      t.timestamps
    end
  end
end
