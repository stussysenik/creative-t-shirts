# frozen_string_literal: true

class OrderMailer < ApplicationMailer
  def confirmation(order)
    @order = order
    @brand = WhiteLabel.config.brand
    mail(to: order.email, subject: "Order Confirmed — #{@order.order_number}")
  end

  def shipped(order)
    @order = order
    @brand = WhiteLabel.config.brand
    @tracking = order.order_events.where(status: "shipped").last&.metadata
    mail(to: order.email, subject: "Your order has shipped — #{@order.order_number}")
  end

  def delivered(order)
    @order = order
    @brand = WhiteLabel.config.brand
    mail(to: order.email, subject: "Your order has been delivered — #{@order.order_number}")
  end
end
