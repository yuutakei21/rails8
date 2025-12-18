class Api::CurrentController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :require_login

  def show
    render json: {
      user: {
        id: current_user.id,
        email: current_user.email,
        name: current_user.name,
        role: current_user.role,
        email_verified: current_user.email_verified?
      }
    }, status: :ok
  end
end
