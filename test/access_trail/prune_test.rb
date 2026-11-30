require "test_helper"

class PruneTest < ActiveSupport::TestCase
  test "pruning removes entries older than the retention period" do
    travel_to(13.months.ago) { record("Old") }

    AccessTrail.prune

    assert_empty AccessTrail::Entry.where(entry_type: "Old")
  end

  private

  def record(entry_type) = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: entry_type)
end
