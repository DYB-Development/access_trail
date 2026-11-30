require "test_helper"

class RecordTest < ActiveSupport::TestCase
  test "an entry names the person and the account by global id" do
    AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_equal [ "gid://dummy/Person/ana", "gid://dummy/Account/acme" ], AccessTrail::Entry.pick(:person_gid, :account_gid)
  end

  test "an entry names the entry type, the record's type, public code and label, a short detail, the network address and the time" do
    travel_to Time.utc(2026, 11, 29, 12) do
      AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed", record_type: "Integration call", record_code: "c4ll", record_label: "Stripe charge", detail: "Opened its bodies", address: "203.0.113.9")
    end

    assert_equal [ "Viewed", "Integration call", "c4ll", "Stripe charge", "Opened its bodies", "203.0.113.9", Time.utc(2026, 11, 29, 12) ], AccessTrail::Entry.pick(:entry_type, :record_type, :record_code, :record_label, :detail, :address, :created_at)
  end

  test "an entry names who the person acted as by global id" do
    AccessTrail.record(person: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")

    assert_equal "gid://dummy/Person/bo", AccessTrail::Entry.pick(:acted_as_gid)
  end

  test "record! writes an entry" do
    AccessTrail.record!(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed", record_label: "Stripe charge")

    assert_equal "Stripe charge", AccessTrail::Entry.pick(:record_label)
  end

  test "record! raises an error when the entry could not be written" do
    assert_raises(AccessTrail::NotRecordedError) { AccessTrail.record!(person: Person.new("ana"), account: Account.new("acme"), entry_type: nil) }
  end
end
