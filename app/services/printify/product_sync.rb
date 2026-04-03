# frozen_string_literal: true

module Printify
  class ProductSync
    def initialize(client: Printify::Client.new)
      @client = client
      @shop_id = Rails.application.credentials.dig(:printify, :shop_id) || ENV["PRINTIFY_SHOP_ID"]
    end

    def call
      products = @client.get("/shops/#{@shop_id}/products.json")
      products["data"]&.each { |p| sync_product(p) }
    end

    private

    def sync_product(data)
      product = Product.find_or_initialize_by(printify_product_id: data["id"])
      product.assign_attributes(
        title: data["title"],
        description: data["description"],
        tagline: data["tags"]&.first,
        base_price_cents: extract_base_price(data),
        printify_blueprint_id: data["blueprint_id"]&.to_s,
        status: data["visible"] ? :active : :draft
      )
      product.save!

      sync_variants(product, data["variants"] || [])
    end

    def sync_variants(product, variants)
      variants.each do |v|
        variant = product.variants.find_or_initialize_by(printify_variant_id: v["id"].to_s)
        variant.assign_attributes(
          size: map_size(v["title"]),
          color: extract_color(v["title"]),
          price_cents: v["price"],
          sku: v["sku"],
          in_stock: v["is_enabled"]
        )
        variant.save!
      end
    end

    def extract_base_price(data)
      variants = data["variants"] || []
      variants.map { |v| v["price"] }.compact.min || 0
    end

    def map_size(title)
      size_str = title&.split("/")&.last&.strip&.downcase
      case size_str
      when "xs" then :xs
      when "s" then :s
      when "m" then :m
      when "l" then :l
      when "xl" then :xl
      when "2xl", "xxl" then :xxl
      when "3xl", "xxxl" then :xxxl
      else :m
      end
    end

    def extract_color(title)
      title&.split("/")&.first&.strip || "Black"
    end
  end
end
