# Changelog

## [Unreleased]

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
