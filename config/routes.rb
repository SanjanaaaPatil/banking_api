Rails.application.routes.draw do
    # Registration routes
    post "/register/client", to: "clients#register_client"
    post "/register/admin",  to: "clients#register_admin"

    # Login routes
    post "/login/client", to: "auth#login_client"
    post "/login/admin",  to: "auth#login_admin"

    # Bank account creation route and also transactions route[deposit, withdraw], along with that view bank statements in detail
    resources :bank_accounts, only: [ :create, :index, :show ] do
      member do
        post :transaction
        get :transactions
        get :statements
      end
    end


    # Beneficiary account
    resources :beneficiaries, only: [ :create, :index ] do
      member do
        patch :approve
      end
    end

    # Transactions from sender to beneficiary
    resources :transactions, only: [ :create ]

    # Admins approve the request of status and admin side management(Admin capabilities)
    namespace :admin do
      resources :transactions, only: [ :index, :update ]
      resources :clients, only: [ :index, :show, :destroy ]
      resources :bank_accounts, only: [ :index, :show ]
      post "announce_downtime", to: "notifications#announce_downtime"
    end

  resources :notifications, only: [ :index ] do
    member do
    patch :mark_as_read
  end
end



  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
