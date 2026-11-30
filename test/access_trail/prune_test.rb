require "test_helper"

class PruneTest < ActiveSupport::TestCase
  test "pruning removes entries older than the retention period" do
    travel_to(13.months.ago) { record("Old") }

    AccessTrail.prune

    assert_empty AccessTrail::Entry.where(entry_type: "Old")
  end

  test "pruning keeps entries within the retention period" do
    travel_to(11.months.ago) { record("Recent") }

    AccessTrail.prune

    assert AccessTrail::Entry.exists?(entry_type: "Recent")
  end

  test "pruning keeps entries within a longer retention period the host sets" do
    AccessTrail.retention = 2.years
    travel_to(18.months.ago) { record("Kept longer") }

    AccessTrail.prune

    assert AccessTrail::Entry.exists?(entry_type: "Kept longer")
  ensure
    AccessTrail.retention = 1.year
  end

  test "pruning writes an entry saying how many entries it removed" do
    travel_to(13.months.ago) { 2.times { record("Old") } }

    AccessTrail.prune

    assert_equal "Removed 2 entries older than 1 year", AccessTrail::Entry.where(entry_type: "Pruned").pick(:detail)
  end

  test "pruning removes nothing when its own entry cannot be written" do
    travel_to(13.months.ago) { record("Old") }

    AccessTrail::Entry.define_singleton_method(:create!) { |**| raise ActiveRecord::StatementInvalid }
    begin
      AccessTrail.prune
    rescue ActiveRecord::StatementInvalid
    end

    assert AccessTrail::Entry.exists?(entry_type: "Old")
  ensure
    AccessTrail::Entry.singleton_class.remove_method(:create!)
  end

  private

  def record(entry_type) = AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: entry_type)
end
