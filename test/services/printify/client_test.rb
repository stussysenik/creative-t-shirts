# frozen_string_literal: true

require "test_helper"

module Printify
  class ClientTest < ActiveSupport::TestCase
    test "autoloads printify error classes" do
      assert Printify::ApiError < StandardError
      assert Printify::RateLimitError < Printify::ApiError
    end
  end
end
