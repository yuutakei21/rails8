class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  include SessionsHelper

  # Protect from CSRF attacks, but allow API requests
  protect_from_forgery with: :exception, unless: -> { request.format.json? }
end
