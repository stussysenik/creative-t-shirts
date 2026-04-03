class ProductsController < ApplicationController
  allow_unauthenticated_access
  def index
    products = Product.active.includes(:variants)

    if params[:q].present?
      products = products.search_by_title(params[:q])
    end

    if params[:collection].present?
      products = products.joins(:collections).where(collections: { slug: params[:collection] })
    end

    if params[:size].present?
      products = products.joins(:variants).where(variants: { size: params[:size], in_stock: true }).distinct
    end

    products = case params[:sort]
    when "price_asc" then products.order(base_price_cents: :asc)
    when "price_desc" then products.order(base_price_cents: :desc)
    when "newest" then products.order(created_at: :desc)
    when "popular" then products.left_joins(:reviews).group(:id).order("AVG(reviews.rating) DESC NULLS LAST")
    else products.order(created_at: :desc)
    end

    @page = [ params[:page].to_i, 1 ].max
    @products = products.limit(PER_PAGE).offset((@page - 1) * PER_PAGE)
    @total_pages = (products.count.to_f / PER_PAGE).ceil
    @collections = Collection.ordered
  end

  def show
    @product = Product.find_by!(slug: params[:id])
    @variants = @product.variants.in_stock.order(:size)
    @reviews = @product.reviews.includes(:user).recent.limit(10)
    @related = Product.active.where.not(id: @product.id).limit(4)
  end
end
