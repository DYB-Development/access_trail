---
name: access_trail-install
description: Use to hook access_trail into a project — adding the gem, copying and running its migrations, mounting the trail page, setting the five required host settings (base controller, person method, layout, reader, name of) and the optional export address, and clearing the boot error that names an unset setting.
tools: Bash, Read, Edit
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, who they acted as, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, narrows it by person, account, entry type and a date range, reads as a list on a phone screen, shows an Export link to the host's export address carrying its filters, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset, and a query that hands the host the same filtered entries the page shows, with each entry's names, and a call that records an export with the filters it used
---

This local follows these steps exactly and invents none. Where a step needs a
value only the host's owner knows, it asks the developer rather than picking one.

## What access_trail is

A Rails engine that stores an append-only table of who accessed which record and
shows it on a mounted, filterable trail page; hook it in when a host app has to
answer who accessed a record and when.

## Interface

- `gem "access_trail"` — the Gemfile line that adds the gem; it brings in
  keystone_ui, which draws the trail page.
- `bin/rails access_trail:install:migrations` — copies the gem's migrations,
  which create the `access_trail_entries` table and add its `acted_as_gid`
  column, into the host's `db/migrate`.
- `mount AccessTrail::Engine` — the line in the host's `config/routes.rb` that
  puts the trail page at a path the host chooses.
- `AccessTrail.base_controller=` — the name, as a String, of the host controller
  the trail page inherits from, so its before-actions, including sign-in, run
  first.
- `AccessTrail.person_method=` — the name, as a Symbol, of the method on that
  controller that returns the signed-in person, or `nil` when no one is signed in.
- `AccessTrail.layout=` — the name, as a String, of the host layout the trail page
  is drawn in.
- `AccessTrail.reader=` — a callable given the signed-in person that returns
  whether that person may read the trail.
- `AccessTrail.name_of=` — a callable given a person or an account that returns
  the name the trail page shows for it.
- `AccessTrail.export_address=` — optional; the address, as a String, of the
  host's own export of the trail. When set, the trail page shows an Export link
  to it carrying the page's current filters as query parameters. When unset, the
  page shows no Export link.
- `AccessTrail::UnsetSettingError` — raised at boot, and again after every code
  reload, while any of the five required settings is unset, with one line per
  unset setting in the form `AccessTrail.<setting> is not set`. The export address
  is not checked.

## How to use it

1. Check that the host runs keystone_ui: its Tailwind build, Stimulus controllers
   and layout theme attributes. If it does not, hand that step to
   `keystone_ui-install` before going on, since the trail page is drawn with it.
2. Add to the host's `Gemfile`:
   ```ruby
   gem "access_trail"
   ```
   Then run `bundle install`.
3. Copy and run the migrations:
   ```sh
   bin/rails access_trail:install:migrations
   bin/rails db:migrate
   ```
   This adds two migration files to `db/migrate` and the `access_trail_entries`
   table, with its `acted_as_gid` column, to `db/schema.rb`.
4. Ask the developer for each of the five required settings. None has a safe
   default:
   - **Base controller** — which host controller signs people in and should run
     before the trail page, such as `"ApplicationController"` or an admin base
     controller.
   - **Person method** — the method on that controller that returns the
     signed-in person, such as `:current_user`. It may be private.
   - **Layout** — which host layout the page is drawn in, such as
     `"application"` or `"admin"`.
   - **Reader** — the rule for who may read the trail, such as
     `->(person) { person.admin? }`.
   - **Name of** — how a person and an account are shown on the page. The same
     callable is given both, so ask whether the two models share a method
     such as `name`, or whether the callable must tell them apart.
5. Ask the developer whether the trail page should show an Export link. If yes,
   ask for the address of the host's export, such as
   `"/csv/exports/access_trail"`. The link appends the page's filters as query
   parameters named `person`, `account`, `entry_type`, `from` and `to`, so the
   host's export must read those. Building that export is out of scope here.
6. Create `config/initializers/access_trail.rb` with the developer's answers:
   ```ruby
   AccessTrail.base_controller = "ApplicationController"
   AccessTrail.person_method = :current_user
   AccessTrail.layout = "application"
   AccessTrail.reader = ->(person) { person.admin? }
   AccessTrail.name_of = ->(person_or_account) { person_or_account.name }
   AccessTrail.export_address = "/csv/exports/access_trail"
   ```
   Leave out the `export_address` line if the developer wants no Export link.
   The settings must be set in an initializer, since the boot check runs once
   initializers have loaded.
7. Ask the developer for the path the trail page should live at, then add the
   mount to `config/routes.rb`, inside any scope or constraint that should guard
   it:
   ```ruby
   mount AccessTrail::Engine => "/access_trail"
   ```
   The trail page is the root of that path.

## Conventions

- Boot the app with `bin/rails runner 'puts :ok'`. An
  `AccessTrail::UnsetSettingError` lists every required setting still unset, one
  per line; set each one in the initializer and boot again.
- Visit the mount path signed in as a person the reader rule allows and confirm
  the page titled "Access trail" loads, with its Person, Account, Entry type,
  From and To filters. Signed out, or signed in as anyone else, the same path
  answers 404 by design, not as a failure.
- With an export address set, confirm the page's Export link points at it and
  carries the filters applied on the page.
- The people and accounts later passed to the gem are stored by global id, so
  their models must include `GlobalID::Identification`, which every Active Record
  model does.
- After upgrading the gem, run `bin/rails access_trail:install:migrations` again
  to copy any migration the new version adds, then `bin/rails db:migrate`.
- Recording entries, recording an export, reading filtered entries and building
  the host's export are out of scope here; hand that work to
  `access_trail-develop`.
