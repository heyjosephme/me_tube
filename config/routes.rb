Rails.application.routes.draw do
  resources :channels, only: [:index, :new, :create, :destroy]

  get "up" => "rails/health#show", as: :rails_health_check

  root "channels#index"
end
