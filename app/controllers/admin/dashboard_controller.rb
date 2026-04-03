module Admin
  class DashboardController < BaseController
    def show
      @orders_today = Order.where("created_at >= ?", Time.current.beginning_of_day).count
      @revenue_today = Order.where(status: [ :paid, :submitted, :in_production, :shipped, :delivered ])
                           .where("created_at >= ?", Time.current.beginning_of_day)
                           .sum(:total_cents)
      @pending_orders = Order.pending.count
      @recent_orders = Order.recent.limit(10)
      @total_products = Product.active.count
      @total_users = User.count
    end
  end
end
