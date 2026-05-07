Rails.application.routes.draw do
  # Events
  resources :events, only: [:index] do
    collection do
      get :sync  # Changed to GET for demo since form POST doesn't work
    end
  end

  # Votes (using GET for demo simplicity since form POST doesn't work)
  get "vote" => "votes#create", as: :vote

  # Authentication
  resources :sessions, only: [:new, :create, :destroy] do
    collection do
      get :callback       # Clerk OAuth callback
      post :verify_clerk  # Verify Clerk user by email
    end
  end

  # Convenience routes
  get "sign_in" => "sessions#new", as: :sign_in
  get "sign_in_test" => "sessions#create", as: :sign_in_test  # Demo/test mode
  get "sign_out" => "sessions#destroy", as: :sign_out

  # Debug routes (development only)
  get "debug" => "debug#index", as: :debug
  get "debug/test_signin" => "debug#test_signin", as: :test_signin

  # Simple click test
  get "test/simple" => "test#simple"
  get "test/clicked" => "test#clicked"

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Root
  root "events#index"
end
