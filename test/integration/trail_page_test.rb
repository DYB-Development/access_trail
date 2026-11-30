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

  test "a visitor who is not signed in is answered not found without the reader setting being asked" do
    get "/trail"

    assert_response :not_found
  end

  test "each entry shows who acted, the entry type, the record's label, the account and the time" do
    travel_to(Time.utc(2026, 11, 29, 12)) { AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed", record_type: "Integration call", record_code: "c4ll", record_label: "Stripe charge") }
    sign_in "ana"

    get "/trail"

    assert_equal [ "Bo", "Viewed", "Stripe charge", "Acme", "November 29, 2026 12:00" ], values_in("tbody tr td")
  end

  test "entries are listed newest first" do
    travel_to(Time.utc(2026, 11, 29, 12)) { AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Older") }
    travel_to(Time.utc(2026, 11, 29, 13)) { AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Newer") }
    sign_in "ana"

    get "/trail"

    assert_equal [ "Newer", "Older" ], values_in("tbody tr td:nth-child(2)")
  end

  test "on a phone screen each entry is shown as a list item with every value under its heading" do
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail"

    assert_equal [ "Who", "Entry type", "Record", "Account", "Time" ], css_select("tbody tr td.ks-table-phone-list-cell span.sm\\:hidden").map(&:text)
  end

  test "an entry whose person was deleted shows the person's global id" do
    AccessTrail.record(person: DeletedRecord.new("gone"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail"

    assert_equal [ "gid://dummy/DeletedRecord/gone" ], values_in("tbody tr td:nth-child(1)")
  end

  test "an entry whose account was deleted shows the account's global id" do
    AccessTrail.record(person: Person.new("bo"), account: DeletedRecord.new("gone"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail"

    assert_equal [ "gid://dummy/DeletedRecord/gone" ], values_in("tbody tr td:nth-child(4)")
  end

  test "a reader narrows the trail with the filter parameters a host's query takes" do
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Exported")
    sign_in "ana"

    get "/trail", params: { entry_type: "Exported" }

    assert_equal [ "Exported" ], values_in("tbody tr td:nth-child(2)")
  end

  test "the person filter offers each person on the trail by name" do
    AccessTrail.record(person: Person.new("cy"), account: Account.new("acme"), entry_type: "Viewed")
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail"

    assert_equal [ [ "", "" ], [ "Bo", "gid://dummy/Person/bo" ], [ "Cy", "gid://dummy/Person/cy" ] ], options_of("person")
  end

  test "the filter form sends the trail page its filters as query parameters" do
    sign_in "ana"

    get "/trail"

    assert_equal [ [ "get", "/trail/" ] ], css_select("form.ks-form").map { |form| [ form["method"], form["action"] ] }
  end

  test "the account filter offers each account on the trail by name" do
    AccessTrail.record(person: Person.new("bo"), account: Account.new("globex"), entry_type: "Viewed")
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail"

    assert_equal [ [ "", "" ], [ "Acme", "gid://dummy/Account/acme" ], [ "Globex", "gid://dummy/Account/globex" ] ], options_of("account")
  end

  test "the entry type filter offers each entry type on the trail" do
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Exported")
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail"

    assert_equal [ [ "", "" ], [ "Exported", "Exported" ], [ "Viewed", "Viewed" ] ], options_of("entry_type")
  end

  test "the date range filter is a from date and a to date" do
    sign_in "ana"

    get "/trail"

    assert_equal [ "from", "to" ], css_select("input[type=date]").map { |input| input["name"] }
  end

  test "the filter form shows the filters the page is narrowed by" do
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail", params: { person: "gid://dummy/Person/bo", account: "gid://dummy/Account/acme", entry_type: "Viewed", from: "2026-11-01", to: "2026-11-30" }

    assert_equal [ "gid://dummy/Person/bo", "gid://dummy/Account/acme", "Viewed", "2026-11-01", "2026-11-30" ], [ "person", "account", "entry_type" ].map { |name| css_select("select[name=#{name}] option[selected]").first&.[]("value") } + [ "from", "to" ].map { |name| css_select("input[name=#{name}]").first["value"] }
  end

  test "with an export address set, the Export link carries the page's filters to that address" do
    AccessTrail.export_address = "/csv/exports/access_trail"
    sign_in "ana"

    get "/trail", params: { entry_type: "Viewed", from: "2026-11-01" }

    assert_equal [ "/csv/exports/access_trail?entry_type=Viewed&from=2026-11-01" ], css_select("a").select { |link| link.text.strip == "Export" }.map { |link| link["href"] }
  ensure
    AccessTrail.export_address = nil
  end

  test "with no export address set, the page shows no Export link" do
    sign_in "ana"

    get "/trail", params: { entry_type: "Viewed" }

    assert_empty css_select("a").select { |link| link.text.strip == "Export" }
  end

  test "filters that match no entry say so" do
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail", params: { entry_type: "Exported" }

    assert_includes response.body, "No entries match these filters."
  end

  test "a reader narrows the trail to a deleted person by the global id the filter offers" do
    AccessTrail.record(person: DeletedRecord.new("gone"), account: Account.new("acme"), entry_type: "Viewed")
    AccessTrail.record(person: Person.new("bo"), account: Account.new("acme"), entry_type: "Viewed")
    sign_in "ana"

    get "/trail", params: { person: "gid://dummy/DeletedRecord/gone" }

    assert_equal [ [ "gid://dummy/DeletedRecord/gone" ], "gid://dummy/DeletedRecord/gone" ], [ values_in("tbody tr td:nth-child(1)"), css_select("select[name=person] option[selected]").first&.text ]
  end

  private

  def sign_in(person) = get("/sign_in", params: { person: person })

  def options_of(name) = css_select("select[name=#{name}] option").map { |option| [ option.text, option["value"].to_s ] }

  def values_in(selector)
    css_select(selector).map { |cell| cell.children.reject { |node| node.name == "span" }.map(&:text).join.strip }
  end
end
