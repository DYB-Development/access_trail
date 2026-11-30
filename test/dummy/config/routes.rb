Rails.application.routes.draw do
  mount AccessTrail::Engine => "/trail"
  get "/sign_in", to: "sessions#create"
  post "/support_sign_in", to: "support_sign_ins#create"
  get "/page", to: "pages#show"
end
