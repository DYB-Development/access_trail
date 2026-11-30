require "test_helper"

class RecordExportTest < ActiveSupport::TestCase
  test "an export is recorded as an Exported entry naming who made it" do
    AccessTrail.record_export(person: Person.new("ana"), account: Account.new("acme"), filters: {})

    assert_equal [ "Exported", "gid://dummy/Person/ana" ], AccessTrail::Entry.pick(:entry_type, :person_gid)
  end
end
