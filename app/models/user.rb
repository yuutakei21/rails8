class User < ApplicationRecord
  has_secure_password

  ROLES = %w[admin user].freeze

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }
  validates :role, inclusion: { in: ROLES }

  before_save :downcase_email

  def admin?
    role == "admin"
  end

  def create_password_reset_token
    self.password_reset_token = SecureRandom.urlsafe_base64
    self.password_reset_sent_at = Time.current
    save(validate: false)
  end

  def password_reset_expired?
    password_reset_sent_at < 2.hours.ago
  end

  # Email verification methods
  def create_email_verification_token
    self.email_verification_token = SecureRandom.urlsafe_base64
    save(validate: false)
  end

  def verify_email!
    update(email_verified_at: Time.current, email_verification_token: nil)
  end

  def email_verified?
    email_verified_at.present?
  end

  def pending_verification?
    !email_verified?
  end

  private

  def downcase_email
    self.email = email.downcase
  end
end
