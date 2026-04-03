# frozen_string_literal: true

module PriceHelper
  def format_price(cents)
    return "$0.00" unless cents
    symbol = WhiteLabel.config.store.currency_symbol || "$"
    "#{symbol}#{'%.2f' % (cents / 100.0)}"
  end
end
