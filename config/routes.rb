Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Web UI routes
  scope module: :web do
    root "posts#pending"
    get "posts/pending", to: "posts#pending", as: :pending_posts
    get "posts/search", to: "posts#search", as: :search_posts_web
    resources :posts, only: [ :index, :show, :edit, :update ] do
      member do
        patch :approve
        patch :reject
      end
    end
  end

  # API v1 namespace
  namespace :api do
    namespace :v1 do
      resources :posts, only: [ :index, :create ] do
        member do
          patch :approve
          patch :reject
        end
      end
    end
  end

  # MCP (Model Context Protocol) endpoint - Streamable HTTP transport
  post "/mcp", to: "mcp#handle"

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
