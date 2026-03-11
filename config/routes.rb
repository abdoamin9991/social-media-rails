Rails.application.routes.draw do
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resources :profiles, only: [ :show, :edit, :update ] do
    resource :follow, only: [ :create, :destroy ]
    get :followers, on: :member
    get :following, on: :member
  end

  resources :groups do
    resource :membership, only: [ :create, :destroy ], controller: "group_memberships"
    get :members, on: :member
  end

  resources :posts, only: [ :index, :show, :create, :destroy ] do
    resource :reaction, only: [ :create, :destroy ]
    resources :comments, only: [ :create, :destroy ] do
      resource :reaction, only: [ :create, :destroy ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  root "posts#index"
end
