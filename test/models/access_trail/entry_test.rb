require "test_helper"

class EntryTest < ActiveSupport::TestCase
  test "a recorded entry cannot be changed" do
    entry = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_raises(ActiveRecord::ReadOnlyRecord) { entry.update!(entry_type: "Changed") }
  end

  test "a recorded entry cannot be removed with delete" do
    entry = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_raises(ActiveRecord::ReadOnlyRecord) { entry.delete }
  end

  test "entries cannot be changed with update_all" do
    AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_raises(ActiveRecord::ReadOnlyRecord) { AccessTrail::Entry.where(entry_type: "Viewed").update_all(entry_type: "Changed") }
  end

  test "a refused update_all leaves the entry as it was" do
    entry = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    begin
      AccessTrail::Entry.update_all(entry_type: "Changed")
    rescue ActiveRecord::ReadOnlyRecord
    end

    assert_equal "Viewed", entry.reload.entry_type
  end

  test "entries cannot be removed with delete_all" do
    AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_raises(ActiveRecord::ReadOnlyRecord) { AccessTrail::Entry.where(entry_type: "Viewed").delete_all }
  end

  test "an entry cannot be overwritten with upsert_all" do
    entry = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_raises(ActiveRecord::ReadOnlyRecord) { AccessTrail::Entry.upsert_all([ { id: entry.id, person_gid: entry.person_gid, account_gid: entry.account_gid, entry_type: "Changed", created_at: entry.created_at } ]) }
  end

  test "an entry names who acted through the host's name setting" do
    entry = AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")

    assert_equal "Bo", entry.person_name
  end

  test "an entry names its account through the host's name setting" do
    entry = AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")

    assert_equal "Acme", entry.account_name
  end

  test "an entry names who the person acted as through the host's name setting" do
    entry = AccessTrail.record(person: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")

    assert_equal "Bo", entry.acted_as_name
  end

  test "an entry where the person acted as nobody else names no one" do
    entry = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Viewed")

    assert_nil entry.acted_as_name
  end

  test "an entry whose person was deleted names the person by global id" do
    entry = AccessTrail.record(person: DeletedRecord.new("gone"), account: Account.new("acme"), entry_type: "Viewed")

    assert_equal "gid://dummy/DeletedRecord/gone", entry.person_name
  end

  test "the entry the prune task writes names the task as who acted" do
    entry = AccessTrail.prune

    assert_equal "access_trail:prune", entry.person_name
  end
end
