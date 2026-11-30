require "test_helper"

class SupportSessionPageTest < ActionDispatch::IntegrationTest
  test "a support session's page shows who, as whom, the account, the reason, the start and the end" do
    support_session = travel_to(Time.utc(2026, 11, 30, 9)) { AccessTrail.start_support_session(staff: Person.new("ana"), acted_as: Person.new("bo"), account: Account.new("acme"), reason: "Reproduce a billing error") }
    travel_to(Time.utc(2026, 11, 30, 10)) { AccessTrail.end_support_session(support_session) }
    sign_in "ana"

    get "/trail/support_sessions/#{support_session.id}"

    assert_equal [ [ "Who", "Ana" ], [ "As whom", "Bo" ], [ "Account", "Acme" ], [ "Reason", "Reproduce a billing error" ], [ "Started", "November 30, 2026 09:00" ], [ "Ended", "November 30, 2026 10:00" ] ], css_select("dl div").map { |row| [ row.at_css("dt").text.strip, row.at_css("dd").text.strip ] }
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })
end
