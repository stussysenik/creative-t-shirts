# frozen_string_literal: true

class DiscountApplier
  def initialize(code:, subtotal_cents:)
    @code = code
    @subtotal_cents = subtotal_cents
  end

  def call
    discount_code = DiscountCode.find_by(code: @code&.strip&.upcase)

    return failure("Invalid discount code") unless discount_code
    return failure("This code has expired") if discount_code.expired?
    return failure("This code has reached its usage limit") if discount_code.usage_limit_reached?
    return failure("This code is no longer active") unless discount_code.active?

    if discount_code.minimum_order_cents && @subtotal_cents < discount_code.minimum_order_cents
      min = discount_code.minimum_order_cents / 100.0
      return failure("Minimum order of $#{'%.2f' % min} required")
    end

    amount = discount_code.calculate_discount(@subtotal_cents)
    success(discount_code: discount_code, discount_cents: amount)
  end

  private

  def success(data)
    OpenStruct.new(success?: true, **data)
  end

  def failure(message)
    OpenStruct.new(success?: false, error: message)
  end
end
