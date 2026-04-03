class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)

    if referral_code = session.delete(:referral_code)
      referrer = User.find_by(referral_code: referral_code)
      @user.referred_by = referrer
    end

    if @user.save
      start_new_session_for(@user)
      redirect_to root_path, notice: "Welcome to #{white_label.brand.name}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.require(:user).permit(:name, :email_address, :password, :password_confirmation)
  end
end
