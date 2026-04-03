# frozen_string_literal: true

require "httpx"

module Printify
  class Client
    BASE_URL = "https://api.printify.com/v1"

    def initialize(api_token: nil)
      @api_token = api_token || Rails.application.credentials.dig(:printify, :api_token) || ENV["PRINTIFY_API_TOKEN"]
    end

    def get(path)
      request(:get, path)
    end

    def post(path, body = {})
      request(:post, path, body)
    end

    def put(path, body = {})
      request(:put, path, body)
    end

    def delete(path)
      request(:delete, path)
    end

    private

    def request(method, path, body = nil)
      url = "#{BASE_URL}#{path}"
      headers = {
        "Authorization" => "Bearer #{@api_token}",
        "Content-Type" => "application/json"
      }

      response = if body
        HTTPX.with(headers: headers).send(method, url, json: body)
      else
        HTTPX.with(headers: headers).send(method, url)
      end

      handle_response(response)
    end

    def handle_response(response)
      case response.status
      when 200..299
        JSON.parse(response.body.to_s)
      when 429
        raise RateLimitError, "Printify API rate limit exceeded"
      else
        raise ApiError, "Printify API error #{response.status}: #{response.body.to_s[0..200]}"
      end
    end
  end

  class ApiError < StandardError; end
  class RateLimitError < ApiError; end
end
