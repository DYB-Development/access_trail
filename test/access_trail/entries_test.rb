require "test_helper"

class EntriesTest < ActiveSupport::TestCase
  test "entries are given newest first" do
    travel_to(Time.utc(2026, 11, 29, 12)) { record(entry_type: "Older") }
    travel_to(Time.utc(2026, 11, 29, 13)) { record(entry_type: "Newer") }

    assert_equal [ "Newer", "Older" ], AccessTrail.entries.map(&:entry_type)
  end

  private

  def record(person: "bo", account: "acme", entry_type: "Viewed")
    AccessTrail.record(person: Person.new(person), account: Account.new(account), entry_type: entry_type)
  end
end
