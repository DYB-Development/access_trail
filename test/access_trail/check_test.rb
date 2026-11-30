require "test_helper"

class CheckTest < ActiveSupport::TestCase
  test "every host setting left unset is named in one error" do
    settings = AccessTrail::SETTINGS.index_with { |setting| AccessTrail.public_send(setting) }
    AccessTrail.reader = nil
    AccessTrail.layout = nil

    error = assert_raises(AccessTrail::UnsetSettingError) { AccessTrail.check! }

    assert_equal [ "AccessTrail.layout is not set", "AccessTrail.reader is not set" ], error.message.lines(chomp: true)
  ensure
    settings.each { |setting, value| AccessTrail.public_send("#{setting}=", value) }
  end
end
