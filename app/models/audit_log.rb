class AuditLog < ApplicationRecord
  belongs_to :user

  validates :action, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :by_user, ->(user_id) { where(user_id: user_id) }
  scope :by_action, ->(action) { where(action: action) }

  def self.log(user:, action:, details: nil, request: nil)
    create!(
      user: user,
      action: action,
      details: details,
      ip_address: request&.remote_ip,
      user_agent: request&.user_agent
    )
  end
end
