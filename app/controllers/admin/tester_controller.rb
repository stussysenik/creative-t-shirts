module Admin
  class TesterController < BaseController
    def show
      @product = Product.new(base_price_cents: 2999, status: :draft)
      @collections = Collection.ordered
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to edit_admin_product_path(@product), notice: "Product created as #{@product.status}"
      else
        @collections = Collection.ordered
        render :show, status: :unprocessable_entity
      end
    end

    private

    def product_params
      params.require(:product).permit(:title, :tagline, :description, :base_price_cents, :status)
    end
  end
end
