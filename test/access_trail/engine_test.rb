require "test_helper"

class EngineTest < ActiveSupport::TestCase
  test "the app refuses to boot while a host setting is left unset" do
    reader = AccessTrail.reader
    AccessTrail.reader = nil

    error = assert_raises(AccessTrail::UnsetSettingError) { Rails.application.reloader.prepare! }

    assert_equal "AccessTrail.reader is not set", error.message
  ensure
    AccessTrail.reader = reader
  end
end
