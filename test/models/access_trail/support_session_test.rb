require "test_helper"

class SupportSessionTest < ActiveSupport::TestCase
  test "a started support session's reason cannot be changed" do
    support_session = start

    assert_raises(ActiveRecord::ReadOnlyRecord) { support_session.update!(reason: "Something else") }
  end

  test "an ended support session's end time cannot be changed" do
    support_session = start
    AccessTrail.end_support_session(support_session)

    assert_raises(ActiveRecord::ReadOnlyRecord) { support_session.update!(ended_at: 1.day.from_now) }
  end

  test "a support session cannot be removed" do
    support_session = start

    assert_raises(ActiveRecord::ReadOnlyRecord) { support_session.destroy }
  end

  private

  def start = AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error")
end
