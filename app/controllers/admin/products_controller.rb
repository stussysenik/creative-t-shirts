module Admin
  class ProductsController < BaseController
    def index
      @products = Product.order(created_at: :desc).includes(:variants, :collections)
    end

    def new
      @product = Product.new
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_products_path, notice: "Product created"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @product = Product.find(params[:id])
    end

    def update
      @product = Product.find(params[:id])
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "Product updated"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      Product.find(params[:id]).destroy
      redirect_to admin_products_path, notice: "Product deleted"
    end

    private

    def product_params
      params.require(:product).permit(:title, :tagline, :description, :base_price_cents, :status, :featured)
    end
  end
end
