Rails.application.routes.draw do
  # format: false so /metars.json etc. don't exist as separate paths
  # (and can't sidestep the rack-attack throttles).
  get '/metars', to: 'metars#index', format: false

  resources :airports, only: [:index, :create], format: false
end
