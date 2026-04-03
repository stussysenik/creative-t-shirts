Rails.application.routes.draw do
  root "pages#home"
  get "about", to: "pages#about"

  # Auth (sessions + passwords already generated)
  resource :session
  resource :registration, only: [ :new, :create ]
  resources :passwords, param: :token

  # Catalog
  resources :products, only: [ :index, :show ]
  resources :collections, only: [ :index, :show ]

  # Cart
  resource :cart, only: [ :show ]
  resources :line_items, only: [ :create, :update, :destroy ]

  # Checkout
  resource :checkout, only: [ :create ] do
    get :success
    get :cancel
  end

  # Orders (authenticated)
  resources :orders, only: [ :index, :show ]

  # Favorites (authenticated)
  resources :favorites, only: [ :index, :create, :destroy ]

  # Reviews
  resources :reviews, only: [ :create ]

  # Webhooks
  namespace :webhooks do
    resource :stripe, only: [ :create ], controller: "stripe"
    resource :printify, only: [ :create ], controller: "printify"
  end

  # Admin
  namespace :admin do
    root to: "dashboard#show"
    resources :products
    resource :tester, only: [ :show, :create ], controller: "tester"
    resources :collections
    resources :orders, only: [ :index, :show ]
    resources :discount_codes
    resources :reviews, only: [ :index, :destroy ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
