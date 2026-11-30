class SupportSignInsController < ApplicationController
  def create
    support_session = start_support_session(acted_as: Person.new(params[:acted_as]), account: Account.new(params[:account]), reason: params[:reason])

    if support_session.persisted?
      head :created
    else
      render plain: support_session.errors.full_messages.to_sentence, status: :unprocessable_entity
    end
  end
end
