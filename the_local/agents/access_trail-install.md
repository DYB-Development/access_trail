---
name: access_trail-install
description: Use to hook access_trail into a project — adding the gem, copying and running its migrations, mounting the trail page, setting the five required host settings (base controller, person method, layout, reader, name of), the optional export address, support session starter, retention period and support session time limit, scheduling the prune task, including the switch in the host's base controller, rendering the support session banner in the host's layout, and clearing the boot errors that name an unset setting or a retention period shorter than one year.
tools: Bash, Read, Edit
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, who they acted as, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, narrows it by person, account, entry type and a date range, reads as a list on a phone screen, shows an Export link to the host's export address carrying its filters, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset, and a query that hands the host the same filtered entries the page shows, with each entry's names, and a call that records an export with the filters it used, and support sessions in which a staff member the host's starter setting allows acts as another person in an account while their own sign-in stays in place, through a switch module the host includes that tells the host who is signed in and who really is signed in, records the start, the end and each page opened, with a banner partial carrying an End button and a page for each session listing who, as whom, the account, the reason, the start, the end and each page opened, and a session that ends by itself on its next page once it is open past the host's time limit or the staff member may no longer start one, and entries that raise an error when anything tries to change or remove them, a prune task the host schedules that removes entries older than the retention period and writes an entry saying how many it removed, a retention period of one year that a host may lengthen and that refuses to boot when shortened, and a strict record call that raises an error when the entry could not be written
---

This local follows these steps exactly and invents none. Where a step needs a
value only the host's owner knows, it asks the developer rather than picking one.

## What access_trail is

A Rails engine that stores an append-only table of who accessed which record,
shows it on a mounted, filterable trail page, removes entries past a retention
period through a scheduled task, and runs support sessions in which a staff member
acts as another person; hook it in when a host app has to answer who accessed a
record and when, or has to let staff act as a customer with every page they open
recorded.

## Interface

- `gem "access_trail"` — the Gemfile line that adds the gem; it brings in
  keystone_ui, which draws the trail page, the support session page and the
  banner.
- `bin/rails access_trail:install:migrations` — copies the gem's six migrations
  into the host's `db/migrate`: they create the `access_trail_entries` table, add
  its `acted_as_gid` column, create the `access_trail_support_sessions` table, add
  a `support_session_id` column and index on each entry, and add and then validate
  a foreign key from that column to the support sessions table.
- `mount AccessTrail::Engine` — the line in the host's `config/routes.rb` that
  puts the trail page, each support session's page and the address the banner's
  End button sends to, under a path the host chooses.
- `AccessTrail.base_controller=` — the name, as a String, of the host controller
  the gem's pages inherit from, so its before-actions, including sign-in, run
  first.
- `AccessTrail.person_method=` — the name, as a Symbol, of the method on that
  controller that returns the person actually signed in, or `nil` when no one is
  signed in.
- `AccessTrail.layout=` — the name, as a String, of the host layout the gem's
  pages are drawn in.
- `AccessTrail.reader=` — a callable given the signed-in person that returns
  whether that person may read the trail and the support session pages.
- `AccessTrail.name_of=` — a callable given a person or an account that returns
  the name the gem's pages and the banner show for it.
- `AccessTrail.export_address=` — optional; the address, as a String, of the
  host's own export of the trail. When set, the trail page shows an Export link
  to it carrying the page's current filters as query parameters. When unset, the
  page shows no Export link.
- `AccessTrail.starter=` — optional; a callable given the staff member's own
  signed-in person that returns whether that person may start a support session.
  While it is unset, every start is refused. An open session whose staff member
  it no longer allows ends on that staff member's next page.
- `AccessTrail.retention=` — optional; how long entries are kept before the prune
  task removes them, as a duration such as `2.years`. It is `1.year` when unset.
  A period shorter than one year stops the app from booting.
- `AccessTrail.session_time_limit=` — optional; how long a support session may
  stay open, as a duration such as `4.hours`. It is `8.hours` when unset. A
  session open longer ends on the staff member's next page.
- `bin/rails access_trail:prune` — removes every entry recorded longer ago than
  the retention period, writes a `Pruned` entry whose detail says how many it
  removed, and prints that detail, such as
  `Removed 120 entries older than 1 year`. When the `Pruned` entry cannot be
  written, it removes nothing. The host schedules it.
- `include AccessTrail::Switch` — the line in a host controller that makes it
  read the open support session, tell the host who is signed in during one, end a
  session past its time limit or whose staff member may no longer start one, and
  record a `Page opened` entry for each request it answers while a session is
  open.
- `render "access_trail/banner"` — the line in a host layout that shows
  `Signed in as <person> in <account>` with an End button while a support
  session is open, and renders nothing otherwise.
- `AccessTrail::UnsetSettingError` — raised at boot, and again after every code
  reload, while any of the five required settings is unset, with one line per
  unset setting in the form `AccessTrail.<setting> is not set`. The export
  address, the starter, the retention period and the time limit are not checked
  by it.
- `AccessTrail::RetentionError` — raised at boot, and again after every code
  reload, with the message `AccessTrail.retention must be at least one year`
  while the retention period is shorter than one year. It is checked only once
  every required setting is set.

## How to use it

1. Check that the host runs keystone_ui: its Tailwind build, Stimulus controllers
   and layout theme attributes. If it does not, hand that step to
   `keystone_ui-install` before going on, since the gem's pages and the banner are
   drawn with it.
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
   This adds six migration files to `db/migrate`, and adds the
   `access_trail_entries` and `access_trail_support_sessions` tables and the
   foreign key between them to `db/schema.rb`. On PostgreSQL the index on
   `support_session_id` is built concurrently, outside a transaction.
4. Ask the developer for each of the five required settings. None has a safe
   default:
   - **Base controller** — which host controller signs people in and should run
     before the gem's pages, such as `"ApplicationController"` or an admin base
     controller.
   - **Person method** — the method on that controller that returns the person
     actually signed in, such as `:current_user`. It may be private. It must keep
     returning the staff member during a support session, never the person they
     act as.
   - **Layout** — which host layout the gem's pages are drawn in, such as
     `"application"` or `"admin"`.
   - **Reader** — the rule for who may read the trail, such as
     `->(person) { person.admin? }`.
   - **Name of** — how a person and an account are shown. The same callable is
     given both, so ask whether the two models share a method such as `name`, or
     whether the callable must tell them apart.
5. Ask the developer whether the trail page should show an Export link. If yes,
   ask for the address of the host's export, such as
   `"/csv/exports/access_trail"`. The link appends the page's filters as query
   parameters named `person`, `account`, `entry_type`, `from` and `to`, so the
   host's export must read those. Building that export is out of scope here.
6. Ask the developer how long entries must be kept. One year is the default and
   the shortest period allowed. If the host's own rules require longer, use that
   period, such as `2.years`.
7. Ask the developer whether the host will run support sessions. If yes, ask for
   the rule for who may start one, such as `->(person) { person.staff? }`, and
   whether a session may stay open for the default eight hours or needs a
   different limit, such as `4.hours`. If no, skip steps 11 and 12 and leave the
   starter and the time limit unset.
8. Create `config/initializers/access_trail.rb` with the developer's answers:
   ```ruby
   AccessTrail.base_controller = "ApplicationController"
   AccessTrail.person_method = :current_user
   AccessTrail.layout = "application"
   AccessTrail.reader = ->(person) { person.admin? }
   AccessTrail.name_of = ->(person_or_account) { person_or_account.name }
   AccessTrail.export_address = "/csv/exports/access_trail"
   AccessTrail.starter = ->(person) { person.staff? }
   AccessTrail.retention = 2.years
   AccessTrail.session_time_limit = 4.hours
   ```
   Leave out the `export_address` line if the developer wants no Export link, the
   `starter` and `session_time_limit` lines if the host will not run support
   sessions, the `retention` line if one year is enough, and the
   `session_time_limit` line if eight hours is enough. The settings must be set in
   an initializer, since the boot check runs once initializers have loaded.
9. Ask the developer for the path the gem's pages should live at, then add the
   mount to `config/routes.rb`, inside any scope or constraint that should guard
   it:
   ```ruby
   mount AccessTrail::Engine => "/access_trail"
   ```
   Do not pass `as:`; the banner reaches the engine's routes by the default name
   `access_trail`. The trail page is the root of that path, and each support
   session's page is at `support_sessions/<id>` under it.
10. Ask the developer how the host runs scheduled jobs, such as cron, a
    `config/recurring.yml` for Solid Queue, or the hosting platform's scheduler,
    and how often the prune task should run, such as once a day. Add the task to
    that scheduler in the form it uses:
    ```sh
    bin/rails access_trail:prune
    ```
    Until it is scheduled, no entry is ever removed.
11. Include the switch in the host controller every signed-in page inherits from,
    usually the one named as the base controller:
    ```ruby
    class ApplicationController < ActionController::Base
      include AccessTrail::Switch
    end
    ```
    The person method must be callable on that controller.
12. Ask the developer which layout or layouts staff use while acting as someone
    else, then add the banner near the top of each one's `<body>`:
    ```erb
    <%= render "access_trail/banner" %>
    ```
    Every controller that renders one of these layouts must include the switch,
    or the page raises an undefined method error.

## Conventions

- Boot the app with `bin/rails runner 'puts :ok'`. An
  `AccessTrail::UnsetSettingError` lists every required setting still unset, one
  per line; set each one in the initializer and boot again. An
  `AccessTrail::RetentionError` means the retention period is under one year;
  raise it to `1.year` or longer, or remove the line.
- Run `bin/rails access_trail:prune` once by hand and confirm it prints a line
  such as `Removed 0 entries older than 1 year`, and that the trail page then
  lists a `Pruned` entry.
- Visit the mount path signed in as a person the reader rule allows and confirm
  the page titled "Access trail" loads, with its Person, Account, Entry type,
  From and To filters. Signed out, or signed in as anyone else, the same path
  answers 404 by design, not as a failure. A support session's page answers the
  same way.
- With an export address set, confirm the page's Export link points at it and
  carries the filters applied on the page.
- With support sessions set up, confirm a page in the bannered layout loads with
  no banner while no session is open.
- The End button sends `DELETE` to the engine and then redirects to `/`, so the
  host must answer `/`.
- The open session's id is kept in the Rails session under
  `:access_trail_support_session_id`; nothing else in the Rails session is changed,
  and the host's own sign-in is never touched.
- The people and accounts later passed to the gem are stored by global id, so
  their models must include `GlobalID::Identification`, which every Active Record
  model does.
- Entries cannot be changed or removed by host code, a console, or a data fix;
  every such attempt raises `ActiveRecord::ReadOnlyRecord`. The prune task is the
  only way entries are removed, so do not add a host task or migration that
  deletes from `access_trail_entries`.
- After upgrading the gem, run `bin/rails access_trail:install:migrations` again
  to copy any migration the new version adds, then `bin/rails db:migrate`.
- Recording entries, recording entries strictly, recording an export, reading
  filtered entries, building the host's export, calling the prune from host code,
  making host code ask the switch who is signed in, and starting and ending
  support sessions from host actions are out of scope here; hand that work to
  `access_trail-develop`.
