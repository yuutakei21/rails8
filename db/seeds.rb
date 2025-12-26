# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create admin user
admin = User.find_or_create_by!(email: 'admin@example.com') do |user|
  user.name = 'Admin User'
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = 'admin'
  user.email_verified_at = Time.current
end

unless admin.email_verified_at
  admin.update!(email_verified_at: Time.current)
end

puts "Created admin user: #{admin.email} (password: password123)"

# Create regular user
regular_user = User.find_or_create_by!(email: 'user@example.com') do |user|
  user.name = 'Regular User'
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = 'user'
  user.email_verified_at = Time.current
end

unless regular_user.email_verified_at
  regular_user.update!(email_verified_at: Time.current)
end

puts "Created regular user: #{regular_user.email} (password: password123)"

# Create some sample audit logs
if AuditLog.count == 0
  5.times do |i|
    AuditLog.create!(
      user: admin,
      action: 'user_login',
      details: "Admin logged in from seed data #{i + 1}",
      ip_address: '127.0.0.1',
      user_agent: 'Mozilla/5.0'
    )
  end

  3.times do |i|
    AuditLog.create!(
      user: regular_user,
      action: 'user_registration',
      details: "User registration event #{i + 1}",
      ip_address: '127.0.0.1',
      user_agent: 'Mozilla/5.0'
    )
  end

  puts "Created #{AuditLog.count} sample audit logs"
end
