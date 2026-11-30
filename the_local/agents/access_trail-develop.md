---
name: access_trail-develop
description: Use PROACTIVELY for recording who viewed, opened, exported or otherwise accessed a record in a host app, for querying those stored entries by person, account, entry type or date range, for building the host's export of the trail with the same filters the trail page uses, and for recording that an export was made — MUST BE USED instead of hand-rolling an audit log table, an access-logging callback, a custom "who looked at this" model or a hand-written filter query over the entries.
tools: Bash, Read, Write, Edit, Grep
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, who they acted as, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, narrows it by person, account, entry type and a date range, reads as a list on a phone screen, shows an Export link to the host's export address carrying its filters, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset, and a query that hands the host the same filtered entries the page shows, with each entry's names, and a call that records an export with the filters it used
---

This local adds access trail entries to host code, reads them back with the trail
page's filters, and builds the host's export of the trail. It follows these steps
exactly, and where a step needs a choice only the host's owner can make, it asks
the developer rather than picking.

## What access_trail is

A Rails engine that keeps an append-only table of who accessed which record, who
they acted as, in which account, and when. The host calls it at the moments it
decides are worth recording, and the gem's trail page lists and filters those
entries. Fire this local when host code needs to record an access, read or filter
recorded accesses, or export them.

## Interface

- `AccessTrail.record` — records one entry and returns it as an
  `AccessTrail::Entry`.
- `AccessTrail.entries` — returns the entries matching the five filters, newest
  first, as an Active Record relation, the same entries the trail page shows for
  the same parameters.
- `AccessTrail.filters` — picks the five filters out of a request's parameters or
  a Hash, as a Hash with Symbol keys, leaving out blank ones.
- `AccessTrail.record_export` — records an `Exported` entry whose detail names
  the filters the export used, and returns it as an `AccessTrail::Entry`.
- `AccessTrail::Entry` — the Active Record model of a stored entry, read-only once
  saved, with the names of its person, acted-as person and account.

## How to use it

### Recording an access

1. Ask the developer which moments are recorded. Name each candidate as an action
   and a record, such as "showing an integration call" or "downloading an
   invoice PDF". The gem records nothing on its own.
2. Ask the developer for the entry type of each moment, such as `"Viewed"` or
   `"Downloaded"`. It is a free String shown on the trail page and offered in its
   entry type filter, so grep the host for existing `AccessTrail.record` calls and
   reuse the spelling already there rather than coining a second one. `"Exported"`
   is the type `AccessTrail.record_export` writes, so use that call for exports
   rather than recording `"Exported"` by hand.
3. In the controller action, job or service where the moment happens, after the
   access has succeeded, call:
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
   - `person:` — required. The person who acted, any object that responds to
     `to_global_id`, which every Active Record model does.
   - `account:` — required. The account the person acted in, under the same rule.
   - `entry_type:` — required. A String.
   - `acted_as:` — optional. The person whose identity was used, under the same
     rule, when it differs from `person:`, such as an admin impersonating a user.
     Ask the developer whether the host has impersonation and, if so, pass the
     impersonated person here and the real person as `person:`.
   - `record_type:` — optional String. A name a person would read, such as
     `"Integration call"`, not a class name.
   - `record_code:` — optional String. The record's public code. If the record has
     no public code, ask the developer which value is safe to show to trail
     readers.
   - `record_label:` — optional String. The label the trail page shows for the
     record.
   - `detail:` — optional String. A short note on what was accessed.
   - `address:` — optional String. The network address, usually
     `request.remote_ip`. Leave it out where there is no request, such as a job.

   The record's type, code and label are copied at the moment of recording, so
   renaming the record later leaves the entry as it was.
4. Never pass a credential, a token, a secret or a request or response body as
   `record_label:` or `detail:`. The trail page shows both values to every reader.
5. Write a test that performs the moment and asserts one new entry exists with the
   expected `entry_type`, `person_gid` and `record_code`.

### Reading entries

6. Read entries with `AccessTrail.entries`, never with a hand-written query that
   repeats the filters:
   ```ruby
   AccessTrail.entries(params)
   AccessTrail.entries(entry_type: "Viewed", from: "2026-11-01")
   AccessTrail.entries
   ```
   It takes a request's parameters or a Hash with Symbol keys and reads only these
   five filters, ignoring every other key:
   - `person` — the global id String of the person who acted, such as
     `user.to_global_id.to_s`.
   - `account` — the global id String of the account.
   - `entry_type` — the exact entry type, such as `"Viewed"`.
   - `from` — a date as `"YYYY-MM-DD"`, keeping entries recorded on or after the
     start of that day.
   - `to` — a date as `"YYYY-MM-DD"`, keeping entries recorded on or before the end
     of that day.

   A blank filter narrows nothing, and so does a date that cannot be read as
   `YYYY-MM-DD`. Days are read in the app's time zone. With no argument it returns
   every entry. A Hash with String keys is read as having no filters, so build one
   with Symbol keys.
7. The result is a relation ordered newest first, so chain onto it as needed:
   ```ruby
   AccessTrail.entries(params)
              .where(account_gid: current_account.to_global_id.to_s)
              .where(record_type: "Integration call", record_code: call.public_code)
   ```
   `AccessTrail.entries` does not scope by account. Where host code shows entries
   to anyone other than a trail reader, chain the current account onto it.
8. To get the filters a request used, call `AccessTrail.filters(params)`. It
   returns only the five filters that are present, such as
   `{ entry_type: "Viewed", from: "2026-11-01" }`, and passing that Hash to
   `AccessTrail.entries` gives the same result as passing `params`.
9. Read each entry through its attributes and its three names:
   - `created_at` — the time it was recorded. There is no `updated_at`.
   - `person_name` — who acted.
   - `acted_as_name` — who they acted as, or `nil` when no `acted_as:` was
     recorded.
   - `account_name` — the account.
   - `entry_type`, `record_type`, `record_code`, `record_label`, `detail` and
     `address` — as recorded.
   - `person_gid`, `acted_as_gid` and `account_gid` — the stored global id
     Strings, for matching and grouping.

   The names come from the naming setting the host configured at install. When
   the person or account has been deleted, its name is its stored global id
   String, so the entry still reads. Each name call looks the person or account
   up, so in a loop over many entries keep a Hash of names keyed by the global id
   rather than calling the name method for every row.

### Building the host's export

The trail page's Export link points at an address the host serves itself, and it
carries the page's filters as query parameters with the same five names. The
gem serves no export. When the host needs one:

10. Ask the developer the export's format, such as CSV, and which columns it
    holds.
11. Ask the developer who may download it. The gem's reader check guards only the
    trail page, not the host's export address, so the export action must refuse
    everyone the trail page refuses. Reuse the host's own rule for trail readers
    rather than writing a second one.
12. In the export action, list the entries and record the export:
    ```ruby
    entries = AccessTrail.entries(params)
    AccessTrail.record_export(
      person: current_user,
      account: current_account,
      filters: params,
      address: request.remote_ip
    )
    ```
    `filters:` takes the same request parameters or Symbol-keyed Hash as
    `AccessTrail.entries`. The recorded entry has the type `"Exported"`, and its
    detail names each filter used in the order person, account, entry type, from,
    to, such as `"Filters: entry_type Viewed, from 2026-11-01"`, or
    `"No filters"` when none was used. `address:` may be left out.
13. Route the export action at the export address the host configured at
    install, so the trail page's Export link reaches it. If no export address is
    configured yet, hand that setting to `access_trail-install`.
14. Write a test that requests the export with a filter and asserts it holds only
    the matching entries, and one that asserts an `Exported` entry was recorded
    with that filter in its detail.

## Conventions

- Record through `AccessTrail.record` or `AccessTrail.record_export`, never through
  `AccessTrail::Entry.create` or `new`, so every entry is stored the same way.
- Filter through `AccessTrail.entries`, never by rewriting its date or filter
  rules, so the host's export always holds what the trail page shows.
- A saved entry is read-only: `update`, `save` and `destroy` on it raise
  `ActiveRecord::ReadOnlyRecord`. Never write code that changes or removes an
  entry.
- A `nil` person or account raises, and so does a `nil` entry type. Record only
  where a signed-in person and an account are both known.
- `AccessTrail.record` raises on failure rather than returning `false`. Ask the
  developer whether a failed recording should stop the access, which is the
  result when the call is left unrescued.
- Adding the gem, the migration, mounting the engine, the host settings and the
  boot error for an unset setting are out of scope here. Hand that work to
  `access_trail-install`.
