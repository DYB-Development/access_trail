require "test_helper"

class RecordExportTest < ActiveSupport::TestCase
  test "an export is recorded as an Exported entry naming who made it" do
    AccessTrail.record_export(person: Person.new("ana"), account: Account.new("acme"), filters: {})

    assert_equal [ "Exported", "gid://dummy/Person/ana" ], AccessTrail::Entry.pick(:entry_type, :person_gid)
  end

  test "an export's entry names the filters it used in its detail" do
    AccessTrail.record_export(person: Person.new("ana"), account: Account.new("acme"), filters: ActionController::Parameters.new("entry_type" => "Viewed", "from" => "2026-11-01", "to" => ""))

    assert_equal "Filters: entry_type Viewed, from 2026-11-01", AccessTrail::Entry.pick(:detail)
  end

  test "an export that used no filters says so in its entry's detail" do
    AccessTrail.record_export(person: Person.new("ana"), account: Account.new("acme"), filters: {})

    assert_equal "No filters", AccessTrail::Entry.pick(:detail)
  end

  test "an export's entry keeps the network address it came from" do
    AccessTrail.record_export(person: Person.new("ana"), account: Account.new("acme"), filters: {}, address: "203.0.113.9")

    assert_equal "203.0.113.9", AccessTrail::Entry.pick(:address)
  end
end
