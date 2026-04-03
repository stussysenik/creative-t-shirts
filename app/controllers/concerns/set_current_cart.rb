module SetCurrentCart
  extend ActiveSupport::Concern

  included do
    helper_method :current_cart
  end

  private

  def current_cart
    @current_cart ||= CartService.new(session)
  end
end
