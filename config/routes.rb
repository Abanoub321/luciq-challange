Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes
  namespace :api do
    namespace :v1 do
      # Applications CRUD
      resources :applications, only: [:index, :create, :show, :update] do
        # Nested chats routes
        resources :chats, only: [:index, :create] do
          # Nested messages routes
          resources :messages, only: [:index, :create] do
            collection do
              get :search  # GET /applications/:id/chats/:id/messages/search?q=...
            end
          end
        end
      end
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
