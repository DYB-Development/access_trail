require "test_helper"
require_relative "../../db/migrate/20261130203952_add_support_session_foreign_key_to_access_trail_entries"

class AddSupportSessionForeignKeyToAccessTrailEntriesTest < ActiveSupport::TestCase
  setup do
    @connection = ActiveRecord::Base.connection
    @migration = AddSupportSessionForeignKeyToAccessTrailEntries.new.tap { |it| it.verbose = false }
  end

  test "installing the foreign key migration adds the foreign key from trail entries to support sessions" do
    @connection.remove_foreign_key :access_trail_entries, column: :support_session_id

    @migration.migrate(:up)

    assert @connection.foreign_key_exists?(:access_trail_entries, :access_trail_support_sessions, column: :support_session_id)
  end
end
