Rails.application.routes.draw do
  devise_for :users

  namespace :api do
    namespace :v1 do
      resources :projects, only: [:index, :show]
      resources :posts, only: [:index, :show]
    end
  end

  # Admin namespace placeholder
  namespace :admin do
    # resources :projects
    # resources :posts
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
