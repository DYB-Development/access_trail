module AccessTrail
  class SupportSessionsController < ApplicationController
    include Switch

    before_action :refuse_unless_reader, only: :show

    def show
      @support_session = SupportSession.find(params[:id])
    end

    def destroy
      end_support_session
      redirect_to "/", status: :see_other
    end
  end
end
