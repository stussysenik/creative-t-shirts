class LineItemsController < ApplicationController
  allow_unauthenticated_access
  def create
    variant = Variant.find(params[:variant_id])
    current_cart.add(variant.id, params[:quantity] || 1)
    redirect_back fallback_location: cart_path, notice: "Added to cart!"
  end

  def update
    current_cart.update_quantity(params[:id], params[:quantity])
    redirect_to cart_path
  end

  def destroy
    current_cart.remove(params[:id])
    redirect_to cart_path, notice: "Item removed"
  end
end
