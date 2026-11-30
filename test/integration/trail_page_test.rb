require "test_helper"

class TrailPageTest < ActionDispatch::IntegrationTest
  test "a reader sees the trail page in the host's layout" do
    sign_in "ana"

    get "/trail"

    assert_equal [ "Dummy", "Access trail" ], [ css_select("title").text, css_select("h1").text ]
  end

  test "a person the reader setting does not allow is answered not found" do
    sign_in "bo"

    get "/trail"

    assert_response :not_found
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })
end
