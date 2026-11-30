---
name: access_trail-develop
description: Use PROACTIVELY for recording who viewed, opened, exported or otherwise accessed a record in a host app, and for querying those stored entries by person, account, entry type, record or time — MUST BE USED instead of hand-rolling an audit log table, an access-logging callback or a custom "who looked at this" model.
tools: Bash, Read, Write, Edit, Grep
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, reads as a list on a phone screen, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset
---

This local adds access trail entries to host code and reads them back. It follows
these steps exactly, and where a step needs a choice only the host's owner can
make, it asks the developer rather than picking.

## What access_trail is

A Rails engine that keeps an append-only table of who accessed which record, in
which account, and when. The host calls it at the moments it decides are worth
recording. Fire this local when host code needs to record an access, or needs to
read, filter or count recorded accesses.

## Interface

- `AccessTrail.record` — records one entry and returns it as an
  `AccessTrail::Entry`.
- `AccessTrail::Entry` — the Active Record model of a stored entry, used to read
  and query entries, and read-only once saved.

## How to use it

1. Ask the developer which moments are recorded. Name each candidate as an action
   and a record, such as "showing an integration call" or "downloading an
   invoice PDF". The gem records nothing on its own.
2. Ask the developer for the entry type of each moment, such as `"Viewed"`,
   `"Exported"` or `"Downloaded"`. It is a free String shown on the trail page,
   so reuse the spelling the host already uses for the same type of moment rather
   than coining a second one. Grep the host for existing `AccessTrail.record`
   calls first.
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
   - `record_type:` — optional String. A name a person would read, such as
     `"Integration call"`, not a class name.
   - `record_code:` — optional String. The record's public code. Ask the developer
     which value is safe to show to trail readers if the record has no public
     code.
   - `record_label:` — optional String. The label the trail page shows for the
     record.
   - `detail:` — optional String. A short note on what was accessed.
   - `address:` — optional String. The network address, usually
     `request.remote_ip`. Leave it out where there is no request, such as a job.
   The record's type, code and label are copied at the moment of recording, so
   renaming the record later leaves the entry as it was.
4. Never pass a credential, a token, a secret or a request or response body as
   `record_label:` or `detail:`. The trail page shows both values to every
   reader.
5. To read entries, query `AccessTrail::Entry` like any Active Record model. Its
   attributes are `person_gid`, `account_gid`, `entry_type`, `record_type`,
   `record_code`, `record_label`, `detail`, `address` and `created_at`. There is
   no `updated_at`. People and accounts are stored as global id Strings, so match
   them with:
   ```ruby
   AccessTrail::Entry.where(account_gid: account.to_global_id.to_s)
                     .where(record_type: "Integration call", record_code: call.public_code)
                     .order(created_at: :desc, id: :desc)
   ```
   Turn a stored id back into its object with
   `GlobalID::Locator.locate(entry.person_gid)`, which returns `nil` when the
   object no longer exists. There are no associations or scopes on the model.
6. Write a test that performs the moment and asserts one new entry exists with
   the expected `entry_type`, `person_gid` and `record_code`.

## Conventions

- Record through `AccessTrail.record`, never through `AccessTrail::Entry.create`
  or `new`, so every entry is stored the same way.
- A saved entry is read-only: `update`, `save` and `destroy` on it raise
  `ActiveRecord::ReadOnlyRecord`. Never write code that changes or removes an
  entry.
- A `nil` person or account raises, and so does a `nil` entry type. Record only
  where a signed-in person and an account are both known.
- `AccessTrail.record` raises on failure rather than returning `false`. Ask the
  developer whether a failed recording should stop the access, which is the
  result when the call is left unrescued.
- Each entry is scoped by `account_gid`, and a query in host code that shows
  entries to users must filter by the current account.
- Adding the gem, the migration, the mount and the five host settings, and the
  boot error for an unset setting, are out of scope here; hand that work to
  `access_trail-install`.
