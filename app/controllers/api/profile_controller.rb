class Api::ProfileController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :require_login

  # GET /api/profile
  def show
    render json: {
      user: {
        id: current_user.id,
        email: current_user.email,
        name: current_user.name,
        role: current_user.role,
        email_verified: current_user.email_verified?,
        created_at: current_user.created_at.strftime("%Y-%m-%d")
      }
    }, status: :ok
  end

  # PATCH /api/profile
  def update
    if current_user.update(profile_params)
      AuditLog.log(
        user: current_user,
        action: "profile_updated",
        details: "User #{current_user.email} updated their profile",
        request: request
      )
      
      render json: {
        user: {
          id: current_user.id,
          email: current_user.email,
          name: current_user.name,
          role: current_user.role,
          email_verified: current_user.email_verified?
        },
        message: "Profile updated successfully"
      }, status: :ok
    else
      render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH /api/profile/password
  def update_password
    unless current_user.authenticate(params[:current_password])
      render json: { errors: ["Current password is incorrect"] }, status: :unauthorized
      return
    end

    if current_user.update(password_params)
      AuditLog.log(
        user: current_user,
        action: "password_changed",
        details: "User #{current_user.email} changed their password",
        request: request
      )
      
      render json: { message: "Password updated successfully" }, status: :ok
    else
      render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:name, :email)
  end

  def password_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
