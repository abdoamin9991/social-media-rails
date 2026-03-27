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
    resources :memberships, only: [], controller: "group_memberships" do
      patch :approve, on: :member
      delete :reject, on: :member
      delete :remove, on: :member
    end
    post :create_post, on: :member
    get :members, on: :member
    get :pending, on: :member
  end

  mount EngineChat::Engine, at: "/chat"

  resources :conversations, only: [ :index, :show, :create ] do
    resources :messages, only: [ :create ]
  end

  resources :posts, only: [ :index, :show, :create, :destroy ] do
    resource :reaction, only: [ :create, :destroy ]
    resources :comments, only: [ :create, :destroy ] do
      resource :reaction, only: [ :create, :destroy ]
    end
  end

  resources :products
  resource :cart, only: [ :show ], controller: "carts"
  resources :cart_items, only: [ :create, :update, :destroy ]
  resources :orders, only: [ :index, :show, :new, :create ]

  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  root "posts#index"
end
