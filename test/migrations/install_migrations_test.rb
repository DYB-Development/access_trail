require "test_helper"

class InstallMigrationsTest < ActiveSupport::TestCase
  test "the install task copies the migration that creates the entries table" do
    Dir.mktmpdir do |destination|
      copied = ActiveRecord::Migration.copy(destination, { "access_trail" => AccessTrail::Engine.paths["db/migrate"].to_a })

      assert_equal [ "CreateAccessTrailEntries" ], copied.map(&:name)
    end
  end
end
