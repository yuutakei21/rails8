class Api::PasswordResetsController < ApplicationController
  skip_before_action :verify_authenticity_token

  # POST /api/password-resets
  def create
    user = User.find_by(email: params[:email]&.downcase)

    if user
      user.create_password_reset_token
      # Use deliver_now in development for immediate email delivery
      if Rails.env.development?
        UserMailer.password_reset(user).deliver_now
      else
        UserMailer.password_reset(user).deliver_later
      end
      render json: { message: "Password reset instructions sent to your email" }, status: :ok
    else
      # Don't reveal whether user exists or not for security
      render json: { message: "Password reset instructions sent to your email" }, status: :ok
    end
  end

  # PATCH /api/password-resets/:token
  def update
    user = User.find_by(password_reset_token: params[:token])

    if user.nil?
      render json: { error: "Invalid or expired reset token" }, status: :not_found
      return
    end

    if user.password_reset_expired?
      render json: { error: "Reset token has expired. Please request a new one." }, status: :unprocessable_entity
      return
    end

    if user.update(password_params.merge(
      password_reset_token: nil,
      password_reset_sent_at: nil
    ))
      render json: { message: "Password has been reset successfully" }, status: :ok
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def password_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
