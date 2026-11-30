require "test_helper"
require_relative "../../db/migrate/20261130203847_add_support_session_to_access_trail_entries"

class AddSupportSessionToAccessTrailEntriesTest < ActiveSupport::TestCase
  setup do
    @connection = ActiveRecord::Base.connection
    @migration = AddSupportSessionToAccessTrailEntries.new.tap { |it| it.verbose = false }
  end

  teardown { AccessTrail::Entry.reset_column_information }

  test "installing the reference migration links trail entries to a support session through an index" do
    @connection.remove_reference :access_trail_entries, :support_session, foreign_key: { to_table: :access_trail_support_sessions }

    @migration.migrate(:up)

    assert @connection.index_exists?(:access_trail_entries, :support_session_id)
  end

  test "installing the reference migration on a host that already has the reference from 0.3.0 runs" do
    assert_nothing_raised { @migration.migrate(:up) }
  end
end
