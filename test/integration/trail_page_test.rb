require "test_helper"

class TrailPageTest < ActionDispatch::IntegrationTest
  test "a reader sees the trail page in the host's layout" do
    sign_in "ana"

    get "/trail"

    assert_equal [ "Dummy", "Access trail" ], [ css_select("title").text, css_select("h1").text ]
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })
end
