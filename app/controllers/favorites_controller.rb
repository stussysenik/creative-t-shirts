class FavoritesController < ApplicationController
  before_action :require_authentication

  def index
    @favorites = Current.user.favorites.includes(product: :variants)
  end

  def create
    product = Product.find(params[:product_id])
    Current.user.favorites.find_or_create_by(product: product)
    redirect_back fallback_location: product_path(product), notice: "Added to favorites"
  end

  def destroy
    favorite = Current.user.favorites.find(params[:id])
    favorite.destroy
    redirect_back fallback_location: favorites_path, notice: "Removed from favorites"
  end
end
