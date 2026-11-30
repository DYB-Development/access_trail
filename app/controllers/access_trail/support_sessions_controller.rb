module AccessTrail
  class SupportSessionsController < ApplicationController
    include Switch

    before_action :refuse_unless_reader, only: :show

    def show
      @support_session = SupportSession.find(params[:id])
      @pages = Entry.where(support_session_id: @support_session.id, entry_type: "Page opened").order(:created_at, :id).map do |entry|
        { page: entry.record_label, request_method: entry.detail, time: helpers.l(entry.created_at, format: :long) }
      end
    end

    def destroy
      end_support_session
      redirect_to "/", status: :see_other
    end
  end
end
