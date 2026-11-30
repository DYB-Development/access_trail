class ApplicationController < ActionController::Base
  include AccessTrail::Switch

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

  def signed_in_person = session[:person] && Person.new(session[:person])
end
