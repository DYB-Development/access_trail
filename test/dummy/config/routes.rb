Rails.application.routes.draw do
  mount AccessTrail::Engine => "/access_trail"
end
