# Changelog

## [Unreleased]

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
