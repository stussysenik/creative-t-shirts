class CartsController < ApplicationController
  allow_unauthenticated_access
  def show
    @items = current_cart.items
    @subtotal = current_cart.subtotal_cents
  end
end
