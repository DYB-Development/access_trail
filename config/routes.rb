AccessTrail::Engine.routes.draw do
  root to: "entries#index"
  delete "support_session", to: "support_sessions#destroy", as: :end_support_session
end
