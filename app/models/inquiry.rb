class Inquiry < ApplicationRecord
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :content, presence: true, length: { minimum: 10, maximum: 5000 }

  scope :recent, -> { order(created_at: :desc) }
end
