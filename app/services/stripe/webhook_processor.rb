# frozen_string_literal: true

module Stripe
  class WebhookProcessor
    def initialize(event)
      @event = event
    end

    def call
      case @event.type
      when "checkout.session.completed"
        handle_checkout_completed
      when "payment_intent.payment_failed"
        handle_payment_failed
      end
    end

    private

    def handle_checkout_completed
      session = @event.data.object
      order = Order.find_by(stripe_checkout_session_id: session.id)
      return unless order
      return if order.paid? || order.status_before_type_cast > 0

      order.update!(stripe_payment_intent_id: session.payment_intent)
      order.record_event!(:paid, { stripe_session_id: session.id })

      SubmitPrintifyOrderJob.perform_later(order.id)
      OrderMailer.confirmation(order).deliver_later
    end

    def handle_payment_failed
      intent = @event.data.object
      order = Order.find_by(stripe_payment_intent_id: intent.id)
      return unless order

      order.record_event!(:cancelled, { reason: "payment_failed" })
    end
  end
end
