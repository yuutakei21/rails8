class UserMailer < ApplicationMailer
  default from: "noreply@boilerplate.com"

  def welcome(user)
    @user = user
    mail(
      to: @user.email,
      subject: "Welcome to Boilerplate!"
    )
  end

  def password_reset(user)
    @user = user
    @reset_url = "#{ENV.fetch('APP_URL', 'http://localhost:3000')}/reset-password?token=#{user.password_reset_token}"
    mail(
      to: @user.email,
      subject: "Password Reset Instructions"
    )
  end

  def email_verification(user)
    @user = user
    @verification_url = "#{ENV.fetch('APP_URL', 'http://localhost:3000')}/verify-email?token=#{user.email_verification_token}"
    mail(
      to: @user.email,
      subject: "Verify Your Email Address"
    )
  end
end
