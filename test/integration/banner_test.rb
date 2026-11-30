require "test_helper"

class BannerTest < ActionDispatch::IntegrationTest
  test "while a support session is open, the banner names the person and the account acted as" do
    sign_in "ana"
    start_support_session

    get "/page"

    assert_equal "Signed in as Bo in Acme", css_select("[role=alert]").text.strip
  end

  test "the banner carries an End button that ends the support session" do
    sign_in "ana"
    start_support_session

    get "/page"

    assert_equal [ [ "/trail/support_session", "delete", "End" ] ], css_select("form").map { |form| [ form["action"], form.at_css("input[name=_method]")&.[]("value"), form.at_css("button").text.strip ] }
  end

  test "with no support session open, no banner is shown" do
    sign_in "ana"

    get "/page"

    assert_empty css_select("[role=alert]")
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })

  def start_support_session = post("/support_sign_in", params: { acted_as: "bo", account: "acme", reason: "Reproduce a billing error" })
end
