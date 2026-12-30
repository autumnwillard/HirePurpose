Rails.application.routes.draw do
  root "homes#show"

  resource :session, only: %i[ new create destroy ]
  resource :registration, only: %i[ new create ]
  resources :passwords, param: :token, only: %i[ new create edit update ]
  resources :joins, path: "join", param: :token, only: %i[ show update ]

  resources :jobs, only: %i[ new create show edit update ] do
    resources :rounds, only: %i[ index create update destroy ] do
      patch :move, on: :member
    end
    resources :members, only: %i[ index create update destroy ]
    resources :invitations, only: :destroy
    resources :candidates, only: %i[ new create ]
  end

  resources :candidates, only: %i[ show edit update destroy ] do
    resource :feedback, only: %i[ edit update ]
    resource :advancement, only: :create
    resource :rejection, only: %i[ create destroy ]
    resources :copies, only: :create
    get "files/:kind", to: "candidate_files#show", as: :file, constraints: { kind: /resume|cover_letter/ }
  end

  resources :evaluations, only: :show

  resource :design, only: :show if Rails.env.local?

  # Returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
