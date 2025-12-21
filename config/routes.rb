Rails.application.routes.draw do
  resources :videos, only: [:index, :update]
  resources :channels, only: [:index, :new, :create, :destroy] do
    collection do
      get :bulk_new
      post :bulk_create
    end
    member do
      post :mark_all_watched
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "videos#index"
end
