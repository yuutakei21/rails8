class Api::SessionsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    user = User.find_by(email: params[:email]&.downcase)

    if user && user.authenticate(params[:password])
      log_in(user)
      AuditLog.log(
        user: user,
        action: "user_login",
        details: "User #{user.email} logged in",
        request: request
      )
      render json: {
        user: {
          id: user.id,
          email: user.email,
          name: user.name,
          role: user.role
        },
        message: "Logged in successfully"
      }, status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  def destroy
    user = current_user
    if user
      AuditLog.log(
        user: user,
        action: "user_logout",
        details: "User #{user.email} logged out",
        request: request
      )
    end
    log_out
    render json: { message: "Logged out successfully" }, status: :ok
  end
end
