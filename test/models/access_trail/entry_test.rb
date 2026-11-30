require "test_helper"

class EntryTest < ActiveSupport::TestCase
  test "a recorded entry cannot be changed" do
    entry = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_raises(ActiveRecord::ReadOnlyRecord) { entry.update!(entry_type: "Changed") }
  end
end
