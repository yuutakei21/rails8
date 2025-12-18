class Api::RegistrationsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    user = User.new(user_params)

    if user.save
      log_in(user)
      
      # Generate email verification token
      user.create_email_verification_token
      
      # Send emails
      if Rails.env.development?
        UserMailer.welcome(user).deliver_now
        UserMailer.email_verification(user).deliver_now
      else
        UserMailer.welcome(user).deliver_later
        UserMailer.email_verification(user).deliver_later
      end
      
      AuditLog.log(
        user: user,
        action: "user_registration",
        details: "New user registered: #{user.email}",
        request: request
      )
      
      render json: {
        user: {
          id: user.id,
          email: user.email,
          name: user.name,
          role: user.role,
          email_verified: user.email_verified?
        },
        message: "Account created successfully. Please check your email to verify your account."
      }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :name)
  end
end
