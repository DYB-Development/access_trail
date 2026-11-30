class SessionsController < ApplicationController
  def create
    session[:person] = params[:person]
    head :ok
  end
end
