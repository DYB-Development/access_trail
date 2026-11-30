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

  test "while a support session is open, each page opened writes an entry naming the staff member as who acted and the person acted as" do
    sign_in "ana"
    start_support_session

    get "/page"

    assert_equal [ "gid://dummy/Person/ana", "gid://dummy/Person/bo", "gid://dummy/Account/acme", AccessTrail::SupportSession.last.id, "Page", "/page", "GET" ], AccessTrail::Entry.where(entry_type: "Page opened").pick(:person_gid, :acted_as_gid, :account_gid, :support_session_id, :record_type, :record_label, :detail)
  end

  test "the request that starts a support session writes no Page opened entry" do
    sign_in "ana"

    start_support_session

    assert_equal [ "Support sign-in started" ], AccessTrail::Entry.pluck(:entry_type)
  end

  test "a support session open longer than the time limit ends on its next page" do
    sign_in "ana"
    start_support_session

    travel 8.hours + 1.minute
    get "/page"

    assert_equal "ana", css_select("#signed_in").text
  end

  test "a support session that ends past its time limit writes an ended entry saying it timed out" do
    sign_in "ana"
    start_support_session

    travel 8.hours + 1.minute
    get "/page"

    assert_equal "Timed out", AccessTrail::Entry.where(entry_type: "Support sign-in ended").pick(:detail)
  end

  test "a support session ends on its next page when the staff member may no longer start one" do
    sign_in "ana"
    start_support_session
    starter = AccessTrail.starter
    AccessTrail.starter = ->(_person) { false }

    get "/page"

    assert_equal "ana", css_select("#signed_in").text
  ensure
    AccessTrail.starter = starter
  end

  test "a support session ended because the staff member may no longer start one writes an ended entry saying so" do
    sign_in "ana"
    start_support_session
    starter = AccessTrail.starter
    AccessTrail.starter = ->(_person) { false }

    get "/page"

    assert_equal "No longer allowed to start a support session", AccessTrail::Entry.where(entry_type: "Support sign-in ended").pick(:detail)
  ensure
    AccessTrail.starter = starter
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })

  def start_support_session(acted_as: "bo") = post("/support_sign_in", params: { acted_as: acted_as, account: "acme", reason: "Reproduce a billing error" })
end
