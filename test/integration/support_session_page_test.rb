require "test_helper"

class SupportSessionPageTest < ActionDispatch::IntegrationTest
  test "a support session's page shows who, as whom, the account, the reason, the start and the end" do
    support_session = travel_to(Time.utc(2026, 11, 30, 9)) { AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error") }
    travel_to(Time.utc(2026, 11, 30, 10)) { AccessTrail.end_support_session(support_session) }
    sign_in "ana"

    get "/trail/support_sessions/#{support_session.id}"

    assert_equal [ [ "Who", "Ana" ], [ "As whom", "Bo" ], [ "Account", "Acme" ], [ "Reason", "Reproduce a billing error" ], [ "Started", "November 30, 2026 09:00" ], [ "Ended", "November 30, 2026 10:00" ] ], css_select("dl div").map { |row| [ row.at_css("dt").text.strip, row.at_css("dd").text.strip ] }
  end

  test "a support session's page lists each page opened during it" do
    sign_in "ana"
    post "/support_sign_in", params: { acted_as: "bo", account: "acme", reason: "Reproduce a billing error" }
    travel_to(Time.utc(2026, 11, 30, 9, 5)) { get "/page" }
    delete "/trail/support_session"

    get "/trail/support_sessions/#{AccessTrail::SupportSession.last.id}"

    assert_equal [ [ "/page", "GET", "November 30, 2026 09:05" ] ], css_select("tbody tr").map { |row| row.css("td").map { |cell| cell.children.reject { |node| node.name == "span" }.map(&:text).join.strip } }
  end

  test "a person the reader setting does not allow is answered not found on a support session's page" do
    support_session = AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error")
    sign_in "bo"

    get "/trail/support_sessions/#{support_session.id}"

    assert_response :not_found
  end

  test "an open support session's page says it is open where the end would be" do
    support_session = AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error")
    sign_in "ana"

    get "/trail/support_sessions/#{support_session.id}"

    assert_equal "Open", css_select("dl div").last.at_css("dd").text.strip
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })
end
