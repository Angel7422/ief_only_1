Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "dashboard#index"

  resources :curriculum_versions do
    resources :learning_objectives
  end

  resources :cycles

  resources :grade_levels

  resources :subjects, only: [ :index, :show ] do
    resources :domains, only: [ :index, :show ]
  end

  resources :school_years

  resources :children, id: /\d+/ do
    resources :child_subjects, only: [ :show ]
    resources :activities
    resources :child_books
    resources :learning_progresses do
      collection do
        get :objectives
      end
    end
    resources :reports do
      member do
        get :preview
        get :pdf
      end
    end
    resources :child_school_years, only: [ :new, :create ]
  end

  resources :children do
    resources :observations do
      collection do
        get :learning_objectives
      end
    end
  end
end
