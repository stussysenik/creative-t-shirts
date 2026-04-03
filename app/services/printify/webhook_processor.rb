# frozen_string_literal: true

module Printify
  class WebhookProcessor
    def initialize(event_type:, data:)
      @event_type = event_type
      @data = data
    end

    def call
      case @event_type
      when "order:created"
        handle_order_created
      when "order:updated"
        handle_order_updated
      when "order:shipment:created"
        handle_shipment_created
      when "order:shipment:delivered"
        handle_shipment_delivered
      end
    end

    private

    def find_order
      Order.find_by(printify_order_id: @data["id"]) ||
        Order.find_by(order_number: @data["external_id"])
    end

    def handle_order_created
      order = find_order
      return unless order

      order.record_event!(:submitted, @data.slice("id", "status"))
    end

    def handle_order_updated
      order = find_order
      return unless order

      status = map_status(@data["status"])
      order.record_event!(status, @data) if status
    end

    def handle_shipment_created
      order = find_order
      return unless order

      tracking = @data.dig("shipments", 0) || {}
      order.record_event!(:shipped, {
        tracking_number: tracking["tracking_number"],
        carrier: tracking["carrier"],
        tracking_url: tracking["tracking_url"]
      })

      OrderMailer.shipped(order).deliver_later
    end

    def handle_shipment_delivered
      order = find_order
      return unless order

      order.record_event!(:delivered, @data)
      OrderMailer.delivered(order).deliver_later
    end

    def map_status(printify_status)
      case printify_status
      when "pending", "in-queue" then :submitted
      when "in-production" then :in_production
      when "shipped" then :shipped
      when "delivered" then :delivered
      when "cancelled" then :cancelled
      end
    end
  end
end
