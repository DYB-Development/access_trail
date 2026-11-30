require "test_helper"

class SupportSessionTest < ActiveSupport::TestCase
  test "a started support session's reason cannot be changed" do
    support_session = start

    assert_raises(ActiveRecord::ReadOnlyRecord) { support_session.update!(reason: "Something else") }
  end

  private

  def start = AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error")
end
