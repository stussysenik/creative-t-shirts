# frozen_string_literal: true

class SubmitPrintifyOrderJob < ApplicationJob
  queue_as :default
  retry_on Printify::ApiError, wait: :polynomially_longer, attempts: 5

  def perform(order_id)
    order = Order.find(order_id)
    return unless order.paid?

    Printify::OrderSubmitter.new(order).call
  end
end
