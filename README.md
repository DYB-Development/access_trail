# access_trail

Records who accessed which record in a host app, and lists those entries on a page.
Each entry names the person who acted, the account they acted in, the type of entry,
the record touched and when. The host decides which moments are recorded and who may
read the trail.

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
People and accounts are stored by global id, so each must include
`GlobalID::Identification`, as every Active Record model does. The entry keeps the
time it was recorded. An entry cannot be changed once it is recorded.

The record is kept as its type, its public code and its label, copied at the time
of recording. Renaming the record later leaves the entry as it was. Never pass a
credential, a secret or a request body as the label or the detail.

### The trail page

Mount the engine:

```ruby
mount AccessTrail::Engine => "/access_trail"
```

The page at the mount path lists every entry, newest first, showing who acted, the
entry type, the record's label, the account and the time. On a phone screen each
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
