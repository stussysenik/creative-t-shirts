class CollectionsController < ApplicationController
  allow_unauthenticated_access
  def index
    @collections = Collection.ordered.includes(products: :variants)
  end

  def show
    @collection = Collection.find_by!(slug: params[:id])
    @page = [ params[:page].to_i, 1 ].max
    products = @collection.products.active.includes(:variants)
    @products = products.limit(PER_PAGE).offset((@page - 1) * PER_PAGE)
    @total_pages = (products.count.to_f / PER_PAGE).ceil
  end
end
