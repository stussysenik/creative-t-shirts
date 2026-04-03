class CheckoutsController < ApplicationController
  before_action :require_authentication

  def create
    return redirect_to cart_path, alert: "Your cart is empty" if current_cart.empty?

    discount_code = nil
    if params[:discount_code].present?
      result = DiscountApplier.new(code: params[:discount_code], subtotal_cents: current_cart.subtotal_cents).call
      discount_code = result.discount_code if result.success?
    end

    order = OrderCreator.new(
      cart_service: current_cart,
      user: Current.user,
      email: Current.user.email_address,
      address_params: address_params,
      discount_code: discount_code
    ).call

    stripe_session = Stripe::CheckoutCreator.new(
      order: order,
      success_url: checkout_success_url(session_id: "{CHECKOUT_SESSION_ID}"),
      cancel_url: checkout_cancel_url
    ).call

    redirect_to stripe_session.url, allow_other_host: true, status: :see_other
  end

  def success
    @order = Order.find_by(stripe_checkout_session_id: params[:session_id])
  end

  def cancel
    redirect_to cart_path, notice: "Checkout cancelled"
  end

  private

  def address_params
    params.require(:address).permit(:first_name, :last_name, :line1, :line2, :city, :state, :zip, :country_code, :phone)
  end
end
