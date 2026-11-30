require "test_helper"

class RecordTest < ActiveSupport::TestCase
  test "an entry names the person and the account by global id" do
    AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_equal [ "gid://dummy/Person/ana", "gid://dummy/Account/acme" ], AccessTrail::Entry.pick(:person_gid, :account_gid)
  end
end
