class Api::EmailVerificationsController < ApplicationController
  skip_before_action :verify_authenticity_token

  # GET /api/email-verifications/:token
  def verify
    user = User.find_by(email_verification_token: params[:token])

    if user.nil?
      render json: { error: "Invalid verification token" }, status: :not_found
      return
    end

    if user.email_verified?
      render json: { message: "Email already verified" }, status: :ok
      return
    end

    if user.verify_email!
      AuditLog.log(
        user: user,
        action: "email_verified",
        details: "User #{user.email} verified their email",
        request: request
      )
      render json: { message: "Email verified successfully!" }, status: :ok
    else
      render json: { error: "Failed to verify email" }, status: :unprocessable_entity
    end
  end

  # POST /api/email-verifications/resend
  def resend
    user = User.find_by(email: params[:email]&.downcase)

    if user.nil?
      # Don't reveal if email exists
      render json: { message: "If your email is in our system, you will receive a verification email" }, status: :ok
      return
    end

    if user.email_verified?
      render json: { error: "Email already verified" }, status: :unprocessable_entity
      return
    end

    user.create_email_verification_token
    if Rails.env.development?
      UserMailer.email_verification(user).deliver_now
    else
      UserMailer.email_verification(user).deliver_later
    end

    render json: { message: "Verification email sent" }, status: :ok
  end
end
