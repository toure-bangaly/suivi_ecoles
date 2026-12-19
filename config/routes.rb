Rails.application.routes.draw do
  resources :ecoles, except: [:destroy] do
    member do
      post :resumer
      post :suggerer_relance
      post :preparer_appel
    end
    collection do
      get :a_relancer
      post :rapport_pedagogique
    end
     resources :contacts, only: [:create]
     resources :relances, only: [:create, :update]
     resources :echanges, only: [:create]
  end
  resources :membres, only: [:index, :new, :create]
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Authentification
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  # Defines the root path route ("/")
  root "ecoles#index"
end
