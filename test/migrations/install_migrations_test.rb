require "test_helper"

class InstallMigrationsTest < ActiveSupport::TestCase
  test "the install task copies the migrations that create the entries table, add who the person acted as, and create the support sessions table" do
    Dir.mktmpdir do |destination|
      copied = ActiveRecord::Migration.copy(destination, { "access_trail" => AccessTrail::Engine.paths["db/migrate"].to_a })

      assert_equal [ "CreateAccessTrailEntries", "AddActedAsGidToAccessTrailEntries", "CreateAccessTrailSupportSessions" ], copied.map(&:name)
    end
  end
end
