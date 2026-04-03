class PagesController < ApplicationController
  allow_unauthenticated_access
  def home
    @featured_products = Product.active.featured.includes(:variants).limit(8)
    @collections = Collection.ordered.limit(6)
  end

  def about
  end
end
