# access_trail

Records who accessed which record in a host app, and lists those entries on a page.
Each entry names the person who acted, who they acted as, the account they acted in,
the type of entry, the record touched and when. The host decides which moments are
recorded and who may read the trail. The trail page can be narrowed by filters, and the
host can ask the gem for the same filtered entries to build its own export.

## Usage

Copy and run the migration that creates the `access_trail_entries` table:

```sh
bin/rails access_trail:install:migrations
bin/rails db:migrate
```

In an initializer, set the five host settings:

```ruby
AccessTrail.base_controller = "ApplicationController"
AccessTrail.person_method = :current_user
AccessTrail.layout = "application"
AccessTrail.reader = ->(person) { person.admin? }
AccessTrail.name_of = ->(person_or_account) { person_or_account.name }
```

- `base_controller` is the name, as a String, of the host controller the trail page
  inherits from. Its before-actions, including sign-in, run before the page.
- `person_method` is the name, as a Symbol, of the method on that controller that
  returns the signed-in person, or `nil` when no one is signed in.
- `layout` is the name of the host layout the trail page is drawn in.
- `reader` is called with the signed-in person and returns whether that person may
  read the trail.
- `name_of` is called with a person or an account and returns the name the trail
  page shows for it.

The app refuses to boot while any of the five is unset. It raises
`AccessTrail::UnsetSettingError` naming every unset setting in one message, and the
check runs again after every code reload.

One more setting is optional:

```ruby
AccessTrail.export_address = "/csv/exports/access_trail"
```

- `export_address` is the address, as a String, of the host's own export of the
  trail. When it is set, the trail page shows an Export link to it carrying the
  page's current filters as query parameters, such as
  `/csv/exports/access_trail?entry_type=Viewed&from=2026-11-01`. When it is not set,
  the page shows no Export link.

### Recording an entry

```ruby
AccessTrail.record(
  person: current_user,
  account: current_account,
  entry_type: "Viewed",
  record_type: "Integration call",
  record_code: call.public_code,
  record_label: call.name,
  detail: "Opened its request and response",
  address: request.remote_ip
)
```

`person`, `account` and `entry_type` are required, and the rest may be left out.
Pass `acted_as:` with the person whose identity was used when it differs from the
person who acted. People and accounts are stored by global id, so each must include
`GlobalID::Identification`, as every Active Record model does. The entry keeps the
time it was recorded. An entry cannot be changed once it is recorded.

The record is kept as its type, its public code and its label, copied at the time
of recording. Renaming the record later leaves the entry as it was. Never pass a
credential, a secret or a request body as the label or the detail.

### Filters

The trail is narrowed by five filters, each a query parameter of the same name:

- `person` — the global id of the person who acted, such as `gid://app/User/42`.
- `account` — the global id of the account.
- `entry_type` — the entry type, such as `Viewed`.
- `from` — a date as `YYYY-MM-DD`, keeping entries recorded on or after it.
- `to` — a date as `YYYY-MM-DD`, keeping entries recorded on or before it.

A blank filter and a date that cannot be read narrow nothing. Dates are read in the
app's time zone.

### Asking for entries

```ruby
AccessTrail.entries(params)
AccessTrail.entries(entry_type: "Viewed", from: "2026-11-01")
```

`AccessTrail.entries` takes a request's parameters or a Hash with Symbol keys, reads
only the five filters from it, and returns the matching `AccessTrail::Entry`
records newest first, as an Active Record relation. Given the parameters of a
trail page address, it returns the same entries that page shows. With no argument it
returns every entry.

`AccessTrail.filters(params)` returns the filters picked out of a request's
parameters as a Hash with Symbol keys, leaving out blank ones.

Each entry carries:

- `created_at` — the time it was recorded.
- `person_name` — who acted.
- `acted_as_name` — who they acted as, or `nil` when they acted as themselves.
- `account_name` — the account.
- `entry_type`, `record_type`, `record_code`, `record_label`, `detail` and
  `address` — as recorded.

The three names come from the host's `name_of` setting. When the person or account
was deleted, the name is its stored global id, so the entry still reads and can
still be filtered by it.

### Recording an export

```ruby
AccessTrail.record_export(person: current_user, account: current_account, filters: params, address: request.remote_ip)
```

`AccessTrail.record_export` records an `Exported` entry naming who made the export,
with the filters it used in the detail, such as `Filters: entry_type Viewed, from
2026-11-01`, or `No filters`. `address` may be left out.

### The trail page

Mount the engine:

```ruby
mount AccessTrail::Engine => "/access_trail"
```

The page at the mount path lists every entry, newest first, showing who acted, the
entry type, the record's label, the account and the time. Above the list, a filter
form narrows it by person, account, entry type and a from and to date. The person and
account filters offer each person and account on the trail by name, and the entry
type filter offers each entry type recorded. The page reads its filters from its
query parameters and lists its entries through `AccessTrail.entries`, so a host's
export given the same parameters holds the same entries. On a phone screen each
entry is shown as a list item with each value under its heading. The page is drawn
with keystone_ui, so the host must run keystone_ui.

A person the `reader` setting does not allow, and a visitor who is not signed in, is
answered not found.

## Installation

```ruby
gem "access_trail"
```

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
