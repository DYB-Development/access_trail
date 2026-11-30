require "test_helper"

class RetentionTest < ActiveSupport::TestCase
  test "entries are kept one year by default" do
    assert_equal 1.year, AccessTrail.retention
  end

  test "the app refuses to boot when the retention period is shorter than one year" do
    AccessTrail.retention = 11.months

    assert_raises(AccessTrail::RetentionError) { Rails.application.reloader.prepare! }
  ensure
    AccessTrail.retention = 1.year
  end
end
