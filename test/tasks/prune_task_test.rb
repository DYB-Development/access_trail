require "test_helper"
require "rake"

class PruneTaskTest < ActiveSupport::TestCase
  setup do
    Rake::Task.define_task(:environment)
    load File.expand_path("../../lib/tasks/access_trail.rake", __dir__) unless Rake::Task.task_defined?("access_trail:prune")
    Rake::Task["access_trail:prune"].reenable
  end

  test "the prune task removes entries older than the retention period" do
    travel_to(13.months.ago) { AccessTrail.record(person: Person.new("ana"), account: Account.new("acme"), entry_type: "Old") }

    capture_io { Rake::Task["access_trail:prune"].invoke }

    assert_empty AccessTrail::Entry.where(entry_type: "Old")
  end
end
