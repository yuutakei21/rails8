# config/initializers/rack_attack.rb

class Rack::Attack
  ### Configure Cache ###
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  ### Throttle Requests ###

  # Throttle login attempts by IP address
  throttle("login/ip", limit: 5, period: 20.seconds) do |req|
    if req.path == "/api/login" && req.post?
      req.ip
    end
  end

  # Throttle login attempts by email parameter
  throttle("login/email", limit: 5, period: 20.seconds) do |req|
    if req.path == "/api/login" && req.post?
      # Get email from request body
      req.params["email"]&.to_s&.downcase&.presence
    end
  end

  # Throttle signup attempts by IP address
  throttle("signup/ip", limit: 3, period: 60.seconds) do |req|
    if req.path == "/api/signup" && req.post?
      req.ip
    end
  end

  # Throttle password reset requests by IP address
  throttle("password_reset/ip", limit: 3, period: 60.seconds) do |req|
    if req.path == "/api/password_resets" && req.post?
      req.ip
    end
  end

  # Throttle password reset requests by email
  throttle("password_reset/email", limit: 3, period: 60.seconds) do |req|
    if req.path == "/api/password_resets" && req.post?
      req.params["email"]&.to_s&.downcase&.presence
    end
  end

  # Throttle email verification resend requests
  throttle("email_verification/ip", limit: 3, period: 60.seconds) do |req|
    if req.path == "/api/email-verifications/resend" && req.post?
      req.ip
    end
  end

  # Generic request throttling per IP (safety net)
  throttle("req/ip", limit: 300, period: 5.minutes) do |req|
    req.ip unless req.path.start_with?("/assets")
  end

  ### Custom Throttle Response ###
  self.throttled_responder = lambda do |env|
    retry_after = env["rack.attack.match_data"][:period]
    [
      429,
      { "Content-Type" => "application/json", "Retry-After" => retry_after.to_s },
      [ { error: "Too many requests. Please try again later." }.to_json ]
    ]
  end

  ### Logging ###
  ActiveSupport::Notifications.subscribe("throttle.rack_attack") do |name, start, finish, request_id, payload|
    req = payload[:request]
    Rails.logger.warn "[Rack::Attack][Throttled] #{req.ip} - #{req.path} - #{payload[:discriminator]}"
  end
end
