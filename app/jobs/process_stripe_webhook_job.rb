# frozen_string_literal: true

class ProcessStripeWebhookJob < ApplicationJob
  queue_as :default

  def perform(event_json)
    event = Stripe::Event.construct_from(JSON.parse(event_json))
    Stripe::WebhookProcessor.new(event).call
  end
end
