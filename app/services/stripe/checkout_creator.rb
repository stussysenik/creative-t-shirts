# frozen_string_literal: true

module Stripe
  class CheckoutCreator
    def initialize(order:, success_url:, cancel_url:)
      @order = order
      @success_url = success_url
      @cancel_url = cancel_url
    end

    def call
      session = ::Stripe::Checkout::Session.create(checkout_params)
      @order.update!(stripe_checkout_session_id: session.id)
      session
    end

    private

    def checkout_params
      {
        mode: "payment",
        line_items: build_line_items,
        shipping_address_collection: { allowed_countries: %w[US CA GB AU] },
        customer_email: @order.email,
        metadata: { order_id: @order.id },
        success_url: @success_url,
        cancel_url: @cancel_url
      }
    end

    def build_line_items
      items = @order.line_items.map do |li|
        {
          price_data: {
            currency: "usd",
            product_data: {
              name: li.product_title,
              description: li.variant_description
            },
            unit_amount: li.price_cents
          },
          quantity: li.quantity
        }
      end

      # Add shipping as a line item if applicable
      if @order.shipping_cents.to_i > 0
        items << {
          price_data: {
            currency: "usd",
            product_data: { name: "Shipping" },
            unit_amount: @order.shipping_cents
          },
          quantity: 1
        }
      end

      # Add discount as a negative line item description (handled via coupon or metadata)
      items
    end
  end
end
