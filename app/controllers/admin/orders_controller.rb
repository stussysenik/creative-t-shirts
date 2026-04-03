module Admin
  class OrdersController < BaseController
    def index
      @orders = Order.recent.includes(:user, :line_items).limit(50)
    end

    def show
      @order = Order.find(params[:id])
      @events = @order.order_events.chronological
    end
  end
end
