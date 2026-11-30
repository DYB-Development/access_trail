require "test_helper"
require_relative "../../db/migrate/20261130201548_create_access_trail_support_sessions"

class CreateAccessTrailSupportSessionsTest < ActiveSupport::TestCase
  setup { @connection = ActiveRecord::Base.connection }

  teardown { AccessTrail::Entry.reset_column_information }

  test "the support sessions migration creates the table and leaves trail entries for the later migrations to link" do
    @connection.remove_reference :access_trail_entries, :support_session, foreign_key: { to_table: :access_trail_support_sessions }
    @connection.drop_table :access_trail_support_sessions

    CreateAccessTrailSupportSessions.new.tap { |it| it.verbose = false }.migrate(:up)

    assert_not @connection.column_exists?(:access_trail_entries, :support_session_id)
  end
end
