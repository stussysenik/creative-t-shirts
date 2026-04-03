class ApplicationController < ActionController::Base
  include Authentication
  include SetCurrentCart
  PER_PAGE = 24

  helper_method :white_label

  private

  def white_label
    WhiteLabel.config
  end

  def require_admin
    redirect_to root_path, alert: "Not authorized" unless Current.user&.admin?
  end
end
