AccessTrail::Engine.routes.draw do
  root to: "entries#index"
  resources :support_sessions, only: :show
  delete "support_session", to: "support_sessions#destroy", as: :end_support_session
end
