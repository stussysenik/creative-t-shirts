# frozen_string_literal: true

class ProcessPrintifyWebhookJob < ApplicationJob
  queue_as :default

  def perform(event_type, data_json)
    data = JSON.parse(data_json)
    Printify::WebhookProcessor.new(event_type: event_type, data: data).call
  end
end
