Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "pwa#manifest", as: :pwa_manifest

  # Display Board - Public-facing display (no authentication required)
  namespace :display_board do
    root "display#index"
    get "display", to: "display#index"
  end

  # Turf Management - Height of Cut, Mow Patterns, Pin Locations
  namespace :turf_management do
    root "turf#index"

    resources :hoc_areas do
      resources :hoc_readings, only: [ :create, :destroy ]
    end
    resources :hoc_readings, only: [ :index ] do
      collection do
        get :daily
        post :bulk_create
      end
    end

    resources :pin_locations
    resources :pin_placements, only: [ :index, :destroy ] do
      collection do
        get :daily
        post :bulk_create
      end
    end

    resources :mow_patterns
    resources :mow_entries, only: [ :index, :destroy ] do
      collection do
        get :daily
        post :bulk_create
      end
    end
  end

  # User Preferences
  post "user_preferences/update_nav_order", to: "user_preferences#update_nav_order"

  # Time Clock
  resources :time_clock, only: [ :index ] do
    collection do
      post "clock_in/:employee_id", to: "time_clock#clock_in", as: :clock_in
      post "clock_out/:employee_id", to: "time_clock#clock_out", as: :clock_out
    end
  end

  # Workboard - Job Management
  namespace :workboard do
    resources :jobs do
      member do
        get :assign
        post :assign
        post :start
        post :complete
      end
      collection do
        post :reorder
        delete :delete_batch
        post :reorder_batches
      end
    end
  end

  # Task Library Management
  resources :tasks do
    member do
      patch :toggle_favorite
      patch :toggle_active
    end
  end

  # Employee Management
  resources :employees do
    member do
      post :clock_in
      post :clock_out
    end
  end

  # Equipment Management
  resources :equipment do
    member do
      post :record_hours
      post :add_fuel
    end
  end

  # Safety Management
  resources :safety_cards do
    member do
      post :publish
      post :sign
    end
    resources :safety_card_items, only: [] do
      member do
        patch :toggle_check
      end
    end
  end

  resources :certifications

  # Reporting - Specific routes must come BEFORE resources to avoid ID conflicts
  get "reports/labor", to: "reports#labor", as: :labor_reports
  get "reports/equipment_utilization", to: "reports#equipment_utilization", as: :equipment_utilization_reports
  get "reports/safety_compliance", to: "reports#safety_compliance", as: :safety_compliance_reports
  resources :reports

  # Measurements - Weather & GDD
  resources :weather_data, controller: "weather_data"

  resources :growing_degree_days, only: [ :index ] do
    collection do
      get :dashboard
      post :calculate
    end
  end

  # Defines the root path route ("/")
  root "workboard/jobs#index"
end
