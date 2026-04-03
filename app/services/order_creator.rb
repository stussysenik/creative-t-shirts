# frozen_string_literal: true

class OrderCreator
  def initialize(cart_service:, user: nil, email:, address_params:, discount_code: nil)
    @cart_service = cart_service
    @user = user
    @email = email
    @address_params = address_params
    @discount_code = discount_code
  end

  def call
    ActiveRecord::Base.transaction do
      order = build_order
      add_line_items(order)
      add_shipping_address(order)
      apply_discount(order)
      calculate_totals(order)
      order.save!
      order.record_event!(:pending)
      @cart_service.clear
      order
    end
  end

  private

  def build_order
    Order.new(
      user: @user,
      email: @email,
      status: :pending
    )
  end

  def add_line_items(order)
    @cart_service.items.each do |item|
      order.line_items.build(
        variant: item.variant,
        product_title: item.product.title,
        variant_description: item.variant.display_name,
        quantity: item.quantity,
        price_cents: item.variant.price_cents
      )
    end
  end

  def add_shipping_address(order)
    order.build_shipping_address(
      @address_params.merge(address_type: :shipping)
    )
  end

  def apply_discount(order)
    return unless @discount_code&.usable?

    order.discount_code = @discount_code
    @discount_code.increment!(:usage_count)
  end

  def calculate_totals(order)
    subtotal = order.line_items.sum { |li| li.total_cents }
    discount = @discount_code&.usable? ? @discount_code.calculate_discount(subtotal) : 0
    shipping = calculate_shipping(subtotal - discount)

    order.subtotal_cents = subtotal
    order.discount_cents = discount
    order.shipping_cents = shipping
    order.total_cents = subtotal - discount + shipping
  end

  def calculate_shipping(after_discount_cents)
    threshold = WhiteLabel.config.store.free_shipping_threshold_cents || 7500
    default_shipping = WhiteLabel.config.store.default_shipping_cents || 499

    after_discount_cents >= threshold ? 0 : default_shipping
  end
end
