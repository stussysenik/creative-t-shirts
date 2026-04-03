# frozen_string_literal: true

class CartService
  attr_reader :session

  def initialize(session)
    @session = session
  end

  def add(variant_id, quantity = 1)
    cart[variant_id.to_s] = (cart[variant_id.to_s] || 0) + quantity.to_i
    save_cart
  end

  def remove(variant_id)
    cart.delete(variant_id.to_s)
    save_cart
  end

  def update_quantity(variant_id, quantity)
    qty = quantity.to_i
    if qty <= 0
      remove(variant_id)
    else
      cart[variant_id.to_s] = [ qty, max_quantity ].min
      save_cart
    end
  end

  def clear
    session[:cart] = {}
  end

  def items
    return [] if cart.empty?

    variants = Variant.includes(:product).where(id: cart.keys)
    variants.map do |variant|
      CartItem.new(
        variant: variant,
        product: variant.product,
        quantity: cart[variant.id.to_s],
        line_total_cents: variant.price_cents * cart[variant.id.to_s]
      )
    end
  end

  def subtotal_cents
    items.sum(&:line_total_cents)
  end

  def item_count
    cart.values.sum
  end

  def empty?
    cart.empty?
  end

  CartItem = Struct.new(:variant, :product, :quantity, :line_total_cents, keyword_init: true) do
    def line_total
      line_total_cents / 100.0
    end
  end

  private

  def cart
    session[:cart] ||= {}
  end

  def save_cart
    session[:cart] = cart
  end

  def max_quantity
    WhiteLabel.config.store.max_cart_quantity || 10
  end
end
