# frozen_string_literal: true

module Printify
  class OrderSubmitter
    def initialize(order, client: Printify::Client.new)
      @order = order
      @client = client
      @shop_id = Rails.application.credentials.dig(:printify, :shop_id) || ENV["PRINTIFY_SHOP_ID"]
    end

    def call
      response = @client.post("/shops/#{@shop_id}/orders.json", order_payload)
      @order.update!(printify_order_id: response["id"])
      @order.record_event!(:submitted, { printify_order_id: response["id"] })
      response
    end

    private

    def order_payload
      address = @order.shipping_address
      {
        external_id: @order.order_number,
        line_items: @order.line_items.includes(variant: :product).map { |li|
          {
            product_id: li.variant.product.printify_product_id,
            variant_id: li.variant.printify_variant_id.to_i,
            quantity: li.quantity
          }
        },
        shipping_method: 1,
        address_to: {
          first_name: address.first_name,
          last_name: address.last_name,
          email: @order.email,
          phone: address.phone || "",
          country: address.country_code,
          region: address.state,
          address1: address.line1,
          address2: address.line2 || "",
          city: address.city,
          zip: address.zip
        }
      }
    end
  end
end
