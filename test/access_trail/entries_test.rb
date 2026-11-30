require "test_helper"

class EntriesTest < ActiveSupport::TestCase
  test "entries are given newest first" do
    travel_to(Time.utc(2026, 11, 29, 12)) { record(entry_type: "Older") }
    travel_to(Time.utc(2026, 11, 29, 13)) { record(entry_type: "Newer") }

    assert_equal [ "Newer", "Older" ], AccessTrail.entries.map(&:entry_type)
  end

  test "entries can be narrowed to one person by global id" do
    record(person: "bo", entry_type: "By Bo")
    record(person: "cy", entry_type: "By Cy")

    assert_equal [ "By Bo" ], AccessTrail.entries(person: "gid://dummy/Person/bo").map(&:entry_type)
  end

  test "entries can be narrowed to one account by global id" do
    record(account: "acme", entry_type: "In Acme")
    record(account: "globex", entry_type: "In Globex")

    assert_equal [ "In Acme" ], AccessTrail.entries(account: "gid://dummy/Account/acme").map(&:entry_type)
  end

  test "entries can be narrowed to one entry type" do
    record(entry_type: "Viewed")
    record(entry_type: "Exported")

    assert_equal [ "Exported" ], AccessTrail.entries(entry_type: "Exported").map(&:entry_type)
  end

  test "entries can be narrowed to those recorded on or after a date" do
    travel_to(Time.utc(2026, 11, 28, 23, 59)) { record(entry_type: "The day before") }
    travel_to(Time.utc(2026, 11, 29, 0, 0)) { record(entry_type: "On the day") }

    assert_equal [ "On the day" ], AccessTrail.entries(from: "2026-11-29").map(&:entry_type)
  end

  test "entries can be narrowed to those recorded on or before a date" do
    travel_to(Time.utc(2026, 11, 29, 23, 59)) { record(entry_type: "On the day") }
    travel_to(Time.utc(2026, 11, 30, 0, 0)) { record(entry_type: "The day after") }

    assert_equal [ "On the day" ], AccessTrail.entries(to: "2026-11-29").map(&:entry_type)
  end

  test "entries can be narrowed by a request's parameters" do
    record(entry_type: "Viewed")
    record(entry_type: "Exported")

    assert_equal [ "Exported" ], AccessTrail.entries(ActionController::Parameters.new("entry_type" => "Exported", "controller" => "exports")).map(&:entry_type)
  end

  test "a filter left blank narrows nothing" do
    record(entry_type: "Viewed")

    assert_equal [ "Viewed" ], AccessTrail.entries(person: "", account: "", entry_type: "", from: "", to: "").map(&:entry_type)
  end

  test "a date that cannot be read narrows nothing" do
    record(entry_type: "Viewed")

    assert_equal [ "Viewed" ], AccessTrail.entries(from: "last week", to: "2026-13-45").map(&:entry_type)
  end

  private

  def record(person: "bo", account: "acme", entry_type: "Viewed")
    AccessTrail.record(person: Person.new(person), account: Account.new(account), entry_type: entry_type)
  end
end
