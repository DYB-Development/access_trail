module AccessTrail
  class SupportSessionsController < ApplicationController
    include Switch

    def destroy
      end_support_session
      redirect_to "/", status: :see_other
    end
  end
end
