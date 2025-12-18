Rails.application.routes.draw do
  namespace :api do
    post "signup", to: "registrations#create"
    post "login", to: "sessions#create"
    delete "logout", to: "sessions#destroy"
    get "current_user", to: "current#show"

    # Password reset
    post "password-resets", to: "password_resets#create"
    patch "password-resets/:token", to: "password_resets#update"

    # Email verification
    get "email-verifications/:token", to: "email_verifications#verify"
    post "email-verifications/resend", to: "email_verifications#resend"

    # User profile
    get "profile", to: "profile#show"
    patch "profile", to: "profile#update"
    patch "profile/password", to: "profile#update_password"

    # Admin user management
    resources :users, only: [ :index, :create, :update, :destroy ]

    # Admin audit logs
    resources :audit_logs, only: [ :index ]

    # Public inquiries
    resources :inquiries, only: [ :create, :index, :destroy ]
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Letter Opener Web UI (development only)
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"

  # Catch-all route for React Router - must be last
  get "*path", to: "home#index", constraints: ->(req) { !req.xhr? && req.format.html? }
end
