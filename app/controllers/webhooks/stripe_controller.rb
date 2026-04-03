module Webhooks
  class StripeController < ApplicationController
    skip_before_action :verify_authenticity_token
    allow_unauthenticated_access

    def create
      payload = request.body.read
      sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
      endpoint_secret = Rails.application.credentials.dig(:stripe, :webhook_secret) || ENV["STRIPE_WEBHOOK_SECRET"]

      begin
        event = ::Stripe::Webhook.construct_event(payload, sig_header, endpoint_secret)
      rescue JSON::ParserError, ::Stripe::SignatureVerificationError
        head :bad_request
        return
      end

      ProcessStripeWebhookJob.perform_later(event.to_json)
      head :ok
    end
  end
end
