# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def welcome(user)
    @user = user
    @brand = WhiteLabel.config.brand
    mail(to: user.email_address, subject: "Welcome to #{@brand.name}!")
  end

  def referral_reward(user, discount_code)
    @user = user
    @discount_code = discount_code
    @brand = WhiteLabel.config.brand
    mail(to: user.email_address, subject: "You earned a referral reward!")
  end
end
