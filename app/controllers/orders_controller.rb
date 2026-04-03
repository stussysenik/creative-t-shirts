class OrdersController < ApplicationController
  before_action :require_authentication

  def index
    @orders = Current.user.orders.recent.includes(:line_items)
  end

  def show
    @order = Current.user.orders.find(params[:id])
    @events = @order.order_events.chronological
  end
end
