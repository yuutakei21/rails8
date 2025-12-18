class Api::AuditLogsController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :require_login
  before_action :require_admin

  def index
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 50
    action_filter = params[:action_filter]
    user_id_filter = params[:user_id]

    logs = AuditLog.includes(:user).recent
    logs = logs.by_action(action_filter) if action_filter.present?
    logs = logs.by_user(user_id_filter) if user_id_filter.present?

    respond_to do |format|
      format.json do
        total = logs.count
        paginated_logs = logs.offset((page - 1) * per_page).limit(per_page)

        render json: {
          logs: paginated_logs.map do |log|
            {
              id: log.id,
              user: {
                id: log.user.id,
                email: log.user.email,
                name: log.user.name
              },
              action: log.action,
              details: log.details,
              ip_address: log.ip_address,
              user_agent: log.user_agent,
              created_at: log.created_at
            }
          end,
          pagination: {
            page: page,
            per_page: per_page,
            total: total,
            total_pages: (total.to_f / per_page).ceil
          }
        }
      end

      format.csv do
        require 'csv'
        
        csv_data = CSV.generate(headers: true) do |csv|
          csv << ["ID", "Date/Time", "User Email", "User Name", "Action", "Details", "IP Address", "User Agent"]
          
          logs.each do |log|
            csv << [
              log.id,
              log.created_at.strftime("%Y-%m-%d %H:%M:%S"),
              log.user.email,
              log.user.name,
              log.action,
              log.details,
              log.ip_address,
              log.user_agent
            ]
          end
        end

        send_data csv_data, filename: "audit_logs_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv", type: 'text/csv'
      end
    end
  end

  private

  def require_admin
    unless current_user&.admin?
      render json: { error: "Admin access required" }, status: :forbidden
    end
  end
end
