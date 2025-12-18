# Configure session store
Rails.application.config.session_store :cookie_store,
  key: "_boilerplate_session",
  same_site: :lax,
  secure: Rails.env.production?,
  httponly: true
