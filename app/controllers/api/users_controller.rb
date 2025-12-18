class Api::UsersController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :require_login
  before_action :require_admin
  before_action :set_user, only: [ :update, :destroy ]

  def index
    users = User.select(:id, :email, :name, :role, :created_at).order(created_at: :desc)
    render json: { users: users }, status: :ok
  end

  def create
    user = User.new(user_params)

    if user.save
      AuditLog.log(
        user: current_user,
        action: "admin_create_user",
        details: "Admin created user: #{user.email} (#{user.role})",
        request: request
      )
      render json: {
        user: {
          id: user.id,
          email: user.email,
          name: user.name,
          role: user.role
        },
        message: "User created successfully"
      }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    old_values = { email: @user.email, name: @user.name, role: @user.role }

    if @user.update(user_update_params)
      changes = []
      changes << "email: #{old_values[:email]} -> #{@user.email}" if old_values[:email] != @user.email
      changes << "name: #{old_values[:name]} -> #{@user.name}" if old_values[:name] != @user.name
      changes << "role: #{old_values[:role]} -> #{@user.role}" if old_values[:role] != @user.role
      changes << "password updated" if params[:user][:password].present?

      AuditLog.log(
        user: current_user,
        action: "admin_update_user",
        details: "Admin updated user #{@user.email}: #{changes.join(', ')}",
        request: request
      )

      render json: {
        user: {
          id: @user.id,
          email: @user.email,
          name: @user.name,
          role: @user.role
        },
        message: "User updated successfully"
      }, status: :ok
    else
      render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    if @user.id == current_user.id
      render json: { error: "Cannot delete your own account" }, status: :forbidden
      return
    end

    user_email = @user.email
    @user.destroy

    AuditLog.log(
      user: current_user,
      action: "admin_delete_user",
      details: "Admin deleted user: #{user_email}",
      request: request
    )

    render json: { message: "User deleted successfully" }, status: :ok
  end

  private

  def set_user
    @user = User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  def require_admin
    unless current_user&.admin?
      render json: { error: "Admin access required" }, status: :forbidden
    end
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :name, :role)
  end

  def user_update_params
    params.require(:user).permit(:email, :name, :role).tap do |permitted|
      permitted[:password] = params[:user][:password] if params[:user][:password].present?
      permitted[:password_confirmation] = params[:user][:password_confirmation] if params[:user][:password_confirmation].present?
    end
  end
end
