require "test_helper"

class RetentionTest < ActiveSupport::TestCase
  test "entries are kept one year by default" do
    assert_equal 1.year, AccessTrail.retention
  end
end
