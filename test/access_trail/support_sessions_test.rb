require "test_helper"

class SupportSessionsTest < ActiveSupport::TestCase
  test "starting a support session records the staff member, the person acted as, the account, the reason and when it started" do
    travel_to(Time.utc(2026, 11, 30, 9)) { start }

    assert_equal [ "gid://dummy/Person/ana", "gid://dummy/Person/bo", "gid://dummy/Account/acme", "Reproduce a billing error", Time.utc(2026, 11, 30, 9), nil ], AccessTrail::SupportSession.pick(:staff_gid, :acted_as_gid, :account_gid, :reason, :started_at, :ended_at)
  end

  test "starting a support session writes a Support sign-in started entry naming the staff member as who acted and the person acted as" do
    support_session = start

    assert_equal [ "Support sign-in started", "gid://dummy/Person/ana", "gid://dummy/Person/bo", "gid://dummy/Account/acme", support_session.id ], AccessTrail::Entry.pick(:entry_type, :person_gid, :acted_as_gid, :account_gid, :support_session_id)
  end

  test "starting a support session is refused, with a message, for a staff member the starter setting does not allow" do
    support_session = start(staff: "bo")

    assert_equal [ false, [ "Bo may not start a support session." ] ], [ support_session.persisted?, support_session.errors.full_messages ]
  end

  test "with no starter setting, starting a support session is refused" do
    starter = AccessTrail.starter
    AccessTrail.starter = nil

    assert_equal [ "Ana may not start a support session." ], start.errors.full_messages
  ensure
    AccessTrail.starter = starter
  end

  test "starting a support session with no reason is refused, with a message" do
    support_session = AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "")

    assert_equal [ false, [ "Reason can't be blank" ] ], [ support_session.persisted?, support_session.errors.full_messages ]
  end

  test "ending a support session records when it ended" do
    support_session = start

    travel_to(Time.utc(2026, 11, 30, 10)) { AccessTrail.end_support_session(support_session) }

    assert_equal Time.utc(2026, 11, 30, 10), support_session.reload.ended_at
  end

  test "ending a support session writes a Support sign-in ended entry naming the staff member as who acted and the person acted as" do
    support_session = start

    AccessTrail.end_support_session(support_session, address: "203.0.113.9")

    assert_equal [ "gid://dummy/Person/ana", "gid://dummy/Person/bo", "gid://dummy/Account/acme", support_session.id, "203.0.113.9" ], AccessTrail::Entry.where(entry_type: "Support sign-in ended").pick(:person_gid, :acted_as_gid, :account_gid, :support_session_id, :address)
  end

  test "a support session's started entry keeps the network address it came from" do
    AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error", address: "203.0.113.9")

    assert_equal "203.0.113.9", AccessTrail::Entry.pick(:address)
  end

  private

  def start(staff: "ana")
    AccessTrail.start_support_session(staff: Person.new(staff), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error")
  end
end
