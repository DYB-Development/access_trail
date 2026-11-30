require "test_helper"

class FiltersTest < ActiveSupport::TestCase
  test "the trail's filters are picked out of a request's parameters, leaving out blank and other values" do
    parameters = ActionController::Parameters.new("person" => "gid://dummy/Person/bo", "account" => "", "from" => "2026-11-01", "controller" => "exports")

    assert_equal({ person: "gid://dummy/Person/bo", from: "2026-11-01" }, AccessTrail.filters(parameters))
  end
end
