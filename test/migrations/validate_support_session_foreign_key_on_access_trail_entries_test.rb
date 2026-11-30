require "test_helper"
require_relative "../../db/migrate/20261130204035_validate_support_session_foreign_key_on_access_trail_entries"

class ValidateSupportSessionForeignKeyOnAccessTrailEntriesTest < ActiveSupport::TestCase
  test "installing the validate migration on a database that cannot validate a foreign key runs" do
    migration = ValidateSupportSessionForeignKeyOnAccessTrailEntries.new.tap { |it| it.verbose = false }

    assert_nothing_raised { migration.migrate(:up) }
  end
end
