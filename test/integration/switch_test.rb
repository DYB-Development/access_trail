require "test_helper"

class SwitchTest < ActionDispatch::IntegrationTest
  test "while a support session is open, the host is told the person acted as is signed in" do
    sign_in "ana"
    start_support_session

    get "/page"

    assert_equal "bo", css_select("#signed_in").text
  end

  test "while a support session is open, the host is told the staff member is the one really signed in" do
    sign_in "ana"
    start_support_session

    get "/page"

    assert_equal "ana", css_select("#really_signed_in").text
  end

  test "starting a support session leaves the host's own sign-in as it was" do
    sign_in "ana"

    start_support_session

    assert_equal "ana", session[:person]
  end

  test "a support session is read only while the staff member who started it is the one signed in" do
    sign_in "ana"
    start_support_session
    sign_in "cy"

    get "/page"

    assert_equal "cy", css_select("#signed_in").text
  end

  test "ending a support session returns the host to reading the staff member as signed in" do
    sign_in "ana"
    start_support_session

    delete "/trail/support_session"
    get "/page"

    assert_equal "ana", css_select("#signed_in").text
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })

  def start_support_session(acted_as: "bo") = post("/support_sign_in", params: { acted_as: acted_as, account: "acme", reason: "Reproduce a billing error" })
end
