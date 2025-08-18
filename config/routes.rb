Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      get "imports/create"
      resources :restaurants do
        resources :menus, only: [:index, :create]
      end
      resources :menus, only: [:show, :update, :destroy] do
        resources :menu_items, only: [:index, :create]
      end
      resources :menu_items, only: [:show, :update, :destroy]
      post 'imports', to: 'imports#create'
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
