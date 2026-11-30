# Changelog

## [Unreleased]

## [0.4.0] - 2026-11-30

### Added
- The `access_trail:prune` task removes every entry older than the retention period and writes a `Pruned` entry saying how many it removed, and `AccessTrail.prune` does the same from code.
- When the `Pruned` entry cannot be written, pruning removes nothing.
- `AccessTrail.retention` sets how long entries are kept, one year by default.
- A retention period shorter than one year stops the app from booting with `AccessTrail::RetentionError`.
- `AccessTrail.session_time_limit` sets how long a support session may stay open, eight hours by default.
- A support session open longer than the time limit ends on its next page and writes a `Support sign-in ended` entry with the detail `Timed out`.
- A support session ends on its next page once `AccessTrail.starter` no longer allows the staff member, and writes a `Support sign-in ended` entry with the detail `No longer allowed to start a support session`.
- `AccessTrail.end_support_session` takes an optional `detail:` for its ended entry.
- `AccessTrail.record!` records an entry and raises `AccessTrail::NotRecordedError` when the entry could not be written.

### Changed
- An entry now also refuses `delete`, and `AccessTrail::Entry` and its queries refuse `update_all`, `delete_all` and `upsert_all`, each raising `ActiveRecord::ReadOnlyRecord` and leaving the entry as it was.

### Install
- Schedule `bin/rails access_trail:prune` in the host, for example once a day.
- Set `AccessTrail.retention` to keep entries longer than one year, and `AccessTrail.session_time_limit` to change the eight-hour limit.

## [0.3.1] - 2026-11-30

### Fixed
- Linking trail entries to a support session is now split into three migrations of its own, so a host running strong_migrations accepts it, installed with `bin/rails access_trail:install:migrations`.
- The first adds the `support_session_id` column with its index added concurrently, the second adds the foreign key without validating it, and the third validates the foreign key.
- The 0.3.0 migration now only creates the `access_trail_support_sessions` table.
- A host that already ran the 0.3.0 migration, and so already has the column and the foreign key, can run the new migrations safely.

## [0.3.0] - 2026-11-30

### Added
- `AccessTrail.start_support_session` starts a support session naming the staff member, the person acted as, the account and a reason, and writes a `Support sign-in started` entry.
- `AccessTrail.end_support_session` records when a support session ended and writes a `Support sign-in ended` entry.
- A support session is refused, with a message, for a staff member the `AccessTrail.starter` setting does not allow, and for a blank reason.
- `AccessTrail::SupportSession` keeps each session, and cannot be changed once started apart from being ended once, or be removed.
- The switch keeps an open session's id in the Rails session under `:access_trail_support_session_id` and leaves the host's own sign-in as it was.
- A host includes `AccessTrail::Switch` in its controller to get `effective_person`, which gives the person acted as while a session is open, `real_person`, which gives the staff member, `support_session`, `start_support_session` and `end_support_session`.
- While a session is open, each request the host's controllers answer writes a `Page opened` entry naming the staff member as who acted and the person acted as.
- The `access_trail/banner` partial names the person and the account acted as and carries an End button, which ends the open session.
- Each support session has a page listing who, as whom, the account, the reason, the start, the end and each page opened.
- Each entry written during a support session is linked to its session.

### Install
- Run `bin/rails access_trail:install:migrations` and then `bin/rails db:migrate` to add the new migration, which creates the `access_trail_support_sessions` table and links trail entries to a session.
- Set `AccessTrail.starter` in an initializer to allow staff members to start support sessions.
- Include `AccessTrail::Switch` in the host's base controller and render `access_trail/banner` in its layout.

## [0.2.0] - 2026-11-30

### Added
- The trail page narrows its entries by person, account, entry type and a from and to date, read from the query parameters `person`, `account`, `entry_type`, `from` and `to`.
- The person, account and entry type filters offer each person, account and entry type on the trail.
- `AccessTrail.entries` takes the same filter parameters the page uses and returns the same entries the page shows, newest first.
- `AccessTrail.filters` picks the trail's filters out of a request's parameters, leaving out blank ones.
- Each entry names who acted, who they acted as and the account through `person_name`, `acted_as_name` and `account_name`.
- `AccessTrail.record` takes an optional `acted_as:` naming who the person acted as.
- `AccessTrail.record_export` records an `Exported` entry naming who made the export and the filters it used.
- The trail page shows an Export link carrying its filters to the address set in `AccessTrail.export_address`, and shows none when it is unset.

### Fixed
- The trail page opens when an entry names a person or account whose record was deleted, and shows that person or account by its global id.

### Install
- Run `bin/rails access_trail:install:migrations` and then `bin/rails db:migrate` to add the column for who the person acted as.
- Set `AccessTrail.export_address` in an initializer to show the Export link.

## [0.1.0] - 2026-11-29

### Added
- `AccessTrail.record` records an entry naming the person, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time.
- People and accounts are stored by global id.
- An entry cannot be changed once it is recorded.
- A mounted trail page lists every entry newest first, showing who acted, the entry type, the record's label, the account and the time.
- On a phone screen the trail page shows each entry as a list item with each value under its heading.
- The trail page is shown only to a person the host's reader setting allows, and answers not found to anyone else, including a visitor who is not signed in.
- The app refuses to boot with `AccessTrail::UnsetSettingError` naming each host setting left unset.
- The gem ships install, develop and info agents that a host installs with the_local.

### Install
- Add `gem "access_trail"` to the Gemfile and run `bundle install`.
- Run `bin/rails access_trail:install:migrations` and then `bin/rails db:migrate` to create the entries table.
- Set `AccessTrail.base_controller`, `AccessTrail.person_method`, `AccessTrail.layout`, `AccessTrail.reader` and `AccessTrail.name_of` in an initializer.
- Mount the trail page with `mount AccessTrail::Engine => "/access_trail"` in `config/routes.rb`.
