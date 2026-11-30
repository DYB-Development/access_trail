Rails.application.routes.draw do
  mount AccessTrail::Engine => "/trail"
  get "/sign_in", to: "sessions#create"
end
