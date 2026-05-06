Rails.application.routes.draw do
  # Events
  resources :events, only: [:index] do
    collection do
      post :sync
    end
  end

  # Votes
  resources :votes, only: [:create]

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Root
  root "events#index"
end
