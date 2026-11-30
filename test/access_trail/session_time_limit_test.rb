require "test_helper"

class SessionTimeLimitTest < ActiveSupport::TestCase
  test "a support session may stay open eight hours by default" do
    assert_equal 8.hours, AccessTrail.session_time_limit
  end
end
