class ReviewsController < ApplicationController
  before_action :require_authentication

  def create
    @product = Product.find(params[:product_id])
    @review = @product.reviews.build(review_params.merge(user: Current.user))

    if @review.save
      redirect_to product_path(@product), notice: "Review submitted!"
    else
      redirect_to product_path(@product), alert: @review.errors.full_messages.join(", ")
    end
  end

  private

  def review_params
    params.require(:review).permit(:rating, :body)
  end
end
