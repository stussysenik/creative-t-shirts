module Webhooks
  class PrintifyController < ApplicationController
    skip_before_action :verify_authenticity_token
    allow_unauthenticated_access

    def create
      data = JSON.parse(request.body.read)
      event_type = data["type"] || request.headers["X-Printify-Event"]

      ProcessPrintifyWebhookJob.perform_later(event_type, data.to_json)
      head :ok
    end
  end
end
