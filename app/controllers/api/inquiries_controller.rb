class Api::InquiriesController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :require_login, only: [ :index, :destroy ]
  before_action :require_admin, only: [ :index, :destroy ]

  # POST /api/inquiries - Public endpoint for guests to submit inquiries
  def create
    inquiry = Inquiry.new(inquiry_params)

    if inquiry.save
      render json: {
        message: "Thank you for your inquiry. We will get back to you soon."
      }, status: :created
    else
      render json: { errors: inquiry.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # GET /api/inquiries - Admin only
  def index
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20

    total_count = Inquiry.count
    offset = (page - 1) * per_page

    inquiries = Inquiry.recent.limit(per_page).offset(offset)

    render json: {
      inquiries: inquiries.map { |inquiry|
        {
          id: inquiry.id,
          email: inquiry.email,
          content: inquiry.content,
          created_at: inquiry.created_at.strftime("%Y-%m-%d %H:%M:%S")
        }
      },
      pagination: {
        current_page: page,
        per_page: per_page,
        total_pages: (total_count.to_f / per_page).ceil,
        total_count: total_count
      }
    }, status: :ok
  end

  # DELETE /api/inquiries/:id - Admin only
  def destroy
    inquiry = Inquiry.find(params[:id])
    inquiry.destroy

    AuditLog.log(
      user: current_user,
      action: "inquiry_deleted",
      details: "Deleted inquiry from #{inquiry.email}",
      request: request
    )

    render json: { message: "Inquiry deleted successfully" }, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Inquiry not found" }, status: :not_found
  end

  private

  def inquiry_params
    params.require(:inquiry).permit(:email, :content)
  end

  def require_admin
    unless current_user&.admin?
      render json: { error: "Admin access required" }, status: :forbidden
    end
  end
end
