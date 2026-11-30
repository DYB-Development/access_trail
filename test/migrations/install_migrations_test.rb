require "test_helper"

class InstallMigrationsTest < ActiveSupport::TestCase
  test "the install task copies the migrations that create the entries table, add who the person acted as, create the support sessions table, link entries to a support session, add its foreign key, and validate it" do
    Dir.mktmpdir do |destination|
      copied = ActiveRecord::Migration.copy(destination, { "access_trail" => AccessTrail::Engine.paths["db/migrate"].to_a })

      assert_equal [ "CreateAccessTrailEntries", "AddActedAsGidToAccessTrailEntries", "CreateAccessTrailSupportSessions", "AddSupportSessionToAccessTrailEntries", "AddSupportSessionForeignKeyToAccessTrailEntries", "ValidateSupportSessionForeignKeyOnAccessTrailEntries" ], copied.map(&:name)
    end
  end
end
