Rails.application.routes.draw do
  resources :videos, only: [:index, :update]
  resources :channels, only: [:index, :new, :create, :destroy] do
    member do
      post :mark_all_watched
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "videos#index"
end
