module Admin
  class DiscountCodesController < BaseController
    def index
      @discount_codes = DiscountCode.order(created_at: :desc)
    end

    def new
      @discount_code = DiscountCode.new
    end

    def create
      @discount_code = DiscountCode.new(discount_code_params)
      if @discount_code.save
        redirect_to admin_discount_codes_path, notice: "Discount code created"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @discount_code = DiscountCode.find(params[:id])
    end

    def update
      @discount_code = DiscountCode.find(params[:id])
      if @discount_code.update(discount_code_params)
        redirect_to admin_discount_codes_path, notice: "Discount code updated"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      DiscountCode.find(params[:id]).destroy
      redirect_to admin_discount_codes_path, notice: "Discount code deleted"
    end

    private

    def discount_code_params
      params.require(:discount_code).permit(:code, :discount_type, :discount_value, :minimum_order_cents, :usage_limit, :active, :expires_at)
    end
  end
end
