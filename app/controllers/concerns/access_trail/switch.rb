module AccessTrail
  module Switch
    extend ActiveSupport::Concern

    SESSION_KEY = :access_trail_support_session_id

    included do
      helper KeystoneUiHelper
      helper_method :effective_person, :real_person, :support_session
      after_action :record_support_page
    end

    def start_support_session(acted_as:, account:, reason:)
      @support_session = nil
      AccessTrail.start_support_session(staff: real_person, acted_as: acted_as, account: account, reason: reason, address: request.remote_ip).tap do |started|
        session[SESSION_KEY] = started.id if started.persisted?
      end
    end

    def end_support_session
      AccessTrail.end_support_session(support_session, address: request.remote_ip) if support_session
      session.delete(SESSION_KEY)
      remove_instance_variable(:@support_session) if defined?(@support_session)
    end

    def effective_person
      support_session ? GlobalID::Locator.locate(support_session.acted_as_gid) : real_person
    end

    def real_person = send(AccessTrail.person_method)

    def record_support_page
      AccessTrail.record_in(support_session, entry_type: "Page opened", record_type: "Page", record_label: request.path, detail: request.request_method, address: request.remote_ip) if support_session
    end

    def support_session
      return @support_session if defined?(@support_session)

      @support_session = open_support_session
    end

    private

    def open_support_session
      found = session[SESSION_KEY] && real_person && SupportSession.find_by(id: session[SESSION_KEY], staff_gid: real_person.to_global_id.to_s, ended_at: nil)
      return found unless found && found.started_at < AccessTrail.session_time_limit.ago

      AccessTrail.end_support_session(found, address: request.remote_ip, detail: "Timed out")
      session.delete(SESSION_KEY)
      nil
    end
  end
end
