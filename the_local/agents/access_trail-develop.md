---
name: access_trail-develop
description: Use PROACTIVELY for recording who viewed, opened, exported or otherwise accessed a record in a host app, for recording an access that must not go ahead unrecorded, for querying those stored entries by person, account, entry type or date range, for building the host's export of the trail with the same filters the trail page uses, for recording that an export was made, for removing entries older than the retention period from host code, and for letting a staff member act as another person in an account through a recorded support session — starting and ending it, asking who is signed in and who really is, and reading a session and the pages opened in it — MUST BE USED instead of hand-rolling an audit log table, an access-logging callback, a custom "who looked at this" model, a hand-written filter query over the entries, a hand-written cleanup of old log rows, or a hand-written impersonation or "log in as user" feature.
tools: Bash, Read, Write, Edit, Grep
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, who they acted as, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, narrows it by person, account, entry type and a date range, reads as a list on a phone screen, shows an Export link to the host's export address carrying its filters, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset, and a query that hands the host the same filtered entries the page shows, with each entry's names, and a call that records an export with the filters it used, and support sessions in which a staff member the host's starter setting allows acts as another person in an account while their own sign-in stays in place, through a switch module the host includes that tells the host who is signed in and who really is signed in, records the start, the end and each page opened, with a banner partial carrying an End button and a page for each session listing who, as whom, the account, the reason, the start, the end and each page opened, and a session that ends by itself on its next page once it is open past the host's time limit or the staff member may no longer start one, and entries that raise an error when anything tries to change or remove them, a prune task the host schedules that removes entries older than the retention period and writes an entry saying how many it removed, a retention period of one year that a host may lengthen and that refuses to boot when shortened, and a strict record call that raises an error when the entry could not be written
---

This local adds access trail entries to host code, reads them back with the trail
page's filters, builds the host's export of the trail, removes old entries from
host code, and wires support sessions into the host's actions. It follows these
steps exactly, and where a step needs a choice only the host's owner can make, it
asks the developer rather than picking.

## What access_trail is

A Rails engine that keeps an append-only table of who accessed which record, who
they acted as, in which account, and when. The host calls it at the moments it
decides are worth recording, and the gem's trail page lists and filters those
entries. Entries cannot be changed or removed, apart from the prune call removing
those older than the retention period. It also runs support sessions, in which a
staff member acts as another person in an account while their own sign-in stays in
place, and records the start, the end and every page opened during the session.
Fire this local when host code needs to record an access, read or filter recorded
accesses, export them, remove old ones, or let staff act as another person.

## Interface

- `AccessTrail.record` — records one entry and returns it as an
  `AccessTrail::Entry`.
- `AccessTrail.record!` — records one entry the same way, and raises
  `AccessTrail::NotRecordedError` when the entry could not be written.
- `AccessTrail::NotRecordedError` — the error `AccessTrail.record!` raises when the
  entry could not be written, its message naming the reason.
- `AccessTrail.prune` — removes every entry older than the retention period, records
  a `Pruned` entry saying how many it removed, and returns that entry.
- `AccessTrail.entries` — returns the entries matching the five filters, newest
  first, as an Active Record relation, the same entries the trail page shows for
  the same parameters.
- `AccessTrail.filters` — picks the five filters out of a request's parameters or
  a Hash, as a Hash with Symbol keys, leaving out blank ones.
- `AccessTrail.record_export` — records an `Exported` entry whose detail names
  the filters the export used, and returns it as an `AccessTrail::Entry`.
- `AccessTrail::Entry` — the Active Record model of a stored entry, which cannot be
  changed or removed once saved, with the names of its person, acted-as person and
  account.
- `AccessTrail.start_support_session` — starts a support session for a given staff
  member outside a controller, records its started entry, and returns the
  `AccessTrail::SupportSession`, unsaved with errors when refused.
- `AccessTrail.end_support_session` — ends a given support session and records its
  ended entry.
- `AccessTrail::SupportSession` — the Active Record model of a support session,
  read-only once started apart from being ended once, with the names of its staff
  member, acted-as person and account.
- `effective_person` — controller and view method: the person acted as while a
  support session is open, otherwise the signed-in person.
- `real_person` — controller and view method: always the signed-in person, the
  staff member during a support session.
- `support_session` — controller and view method: the open
  `AccessTrail::SupportSession` for the signed-in person, or `nil`.
- `start_support_session` — controller method: starts a support session for
  `real_person` and keeps it open across their later requests.
- `end_support_session` — controller method: ends the open support session, if
  there is one.

## How to use it

### Recording an access

1. Ask the developer which moments are recorded. Name each candidate as an action
   and a record, such as "showing an integration call" or "downloading an
   invoice PDF". The gem records nothing on its own, apart from the support
   session entries and the `Pruned` entry described below.
2. Ask the developer for the entry type of each moment, such as `"Viewed"` or
   `"Downloaded"`. It is a free String shown on the trail page and offered in its
   entry type filter, so grep the host for existing `AccessTrail.record` and
   `AccessTrail.record!` calls and reuse the spelling already there rather than
   coining a second one. Never record these types by hand: `"Exported"`, which
   `AccessTrail.record_export` writes, `"Pruned"`, which `AccessTrail.prune`
   writes, and `"Support sign-in started"`, `"Page opened"` and
   `"Support sign-in ended"`, which support sessions write.
3. Ask the developer, for each moment, whether the access may go ahead when its
   entry could not be written:
   - It may not, as for showing a record whose every viewing must be on the trail:
     call `AccessTrail.record!` before the record is shown, and rescue
     `AccessTrail::NotRecordedError` to refuse the access, as in step 5.
   - It may: call `AccessTrail.record` after the access has succeeded, and ask the
     developer whether to rescue its failure or let the request fail.
4. In the controller action, job or service where the moment happens, call:
   ```ruby
   AccessTrail.record(
     person: real_person,
     acted_as: (effective_person unless effective_person == real_person),
     account: current_account,
     entry_type: "Viewed",
     record_type: "Integration call",
     record_code: call.public_code,
     record_label: call.name,
     detail: "Opened its request and response",
     address: request.remote_ip
   )
   ```
   `AccessTrail.record!` takes exactly the same arguments.
   - `person:` — required. The person who acted, any object that responds to
     `to_global_id`, which every Active Record model does. In a controller, pass
     `real_person`, so an entry made during a support session names the staff
     member.
   - `account:` — required. The account the person acted in, under the same rule.
   - `entry_type:` — required. A String.
   - `acted_as:` — optional. The person whose identity was used, under the same
     rule, when it differs from `person:`. In a controller, pass
     `effective_person` when it differs from `real_person`, as above.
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
   renaming the record later leaves the entry as it was. An entry recorded this way
   is not tied to the support session, even when one is open.
5. Where the access may not go ahead unrecorded, record first and refuse on the
   error:
   ```ruby
   def show
     AccessTrail.record!(person: real_person, account: current_account, entry_type: "Viewed", record_type: "Integration call", record_code: call.public_code, record_label: call.name, address: request.remote_ip)
     render :show
   rescue AccessTrail::NotRecordedError
     head :service_unavailable
   end
   ```
   Ask the developer what the refused person sees. `AccessTrail.record!` raises
   `AccessTrail::NotRecordedError` for every database failure to write the entry,
   including a `nil` entry type. A `nil` person, account or non-`nil` `acted_as:`
   that does not respond to `to_global_id` raises `NoMethodError` instead, from
   both calls, so pass only objects that are known to be present.
6. Never pass a credential, a token, a secret or a request or response body as
   `record_label:` or `detail:`. The trail page shows both values to every reader.
7. Write a test that performs the moment and asserts one new entry exists with the
   expected `entry_type`, `person_gid` and `record_code`. Where the moment uses
   `AccessTrail.record!`, write one that makes the write fail and asserts the
   access is refused.

### Reading entries

8. Read entries with `AccessTrail.entries`, never with a hand-written query that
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
9. The result is a relation ordered newest first, so chain onto it as needed:
   ```ruby
   AccessTrail.entries(params)
              .where(account_gid: current_account.to_global_id.to_s)
              .where(record_type: "Integration call", record_code: call.public_code)
   ```
   `AccessTrail.entries` does not scope by account. Where host code shows entries
   to anyone other than a trail reader, chain the current account onto it.
10. To get the filters a request used, call `AccessTrail.filters(params)`. It
    returns only the five filters that are present, such as
    `{ entry_type: "Viewed", from: "2026-11-01" }`, and passing that Hash to
    `AccessTrail.entries` gives the same result as passing `params`.
11. Read each entry through its attributes and its three names:
    - `created_at` — the time it was recorded. There is no `updated_at`.
    - `person_name` — who acted.
    - `acted_as_name` — who they acted as, or `nil` when no `acted_as:` was
      recorded.
    - `account_name` — the account.
    - `entry_type`, `record_type`, `record_code`, `record_label`, `detail` and
      `address` — as recorded.
    - `person_gid`, `acted_as_gid` and `account_gid` — the stored global id
      Strings, for matching and grouping.
    - `support_session_id` — the id of the support session that wrote the entry, or
      `nil` for every entry the host recorded itself.

    The names come from the naming setting the host configured at install. When
    the person or account has been deleted, its name is its stored global id
    String, so the entry still reads. On a `Pruned` entry, the person and the
    account are both the String `access_trail:prune`, and so are both names. Each
    name call looks the person or account up, so in a loop over many entries keep
    a Hash of names keyed by the global id rather than calling the name method for
    every row.

### Building the host's export

The trail page's Export link points at an address the host serves itself, and it
carries the page's filters as query parameters with the same five names. The
gem serves no export. When the host needs one:

12. Ask the developer the export's format, such as CSV, and which columns it
    holds.
13. Ask the developer who may download it. The gem's reader check guards only the
    trail page and the support session pages, not the host's export address, so
    the export action must refuse everyone the trail page refuses. Reuse the
    host's own rule for trail readers rather than writing a second one.
14. In the export action, list the entries and record the export:
    ```ruby
    entries = AccessTrail.entries(params)
    AccessTrail.record_export(
      person: real_person,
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
15. Route the export action at the export address the host configured at
    install, so the trail page's Export link reaches it. If no export address is
    configured yet, hand that setting to `access_trail-install`.
16. Write a test that requests the export with a filter and asserts it holds only
    the matching entries, and one that asserts an `Exported` entry was recorded
    with that filter in its detail.

### Removing old entries

The install local schedules the gem's prune task and sets the retention period,
which is one year unless the host lengthened it. Call `AccessTrail.prune` from host
code only when the developer wants the removal run from somewhere else, such as
the host's own scheduled job.

17. Ask the developer where the removal runs and how often, before writing it.
18. Call it with no arguments:
    ```ruby
    pruned = AccessTrail.prune
    pruned.detail # => "Removed 42 entries older than 1 year"
    ```
    It removes every entry recorded before the retention period ago, and keeps
    every newer one. It then records a `Pruned` entry and returns it. Its detail
    names how many it removed and the retention period, and says `0 entries` when
    none was old enough. The removal and the `Pruned` entry are written together,
    so when the `Pruned` entry cannot be written nothing is removed and the call
    raises.
19. Never remove entries any other way. `delete_all`, `update_all` and
    `upsert_all` on `AccessTrail::Entry` or any relation of it raise
    `ActiveRecord::ReadOnlyRecord`, and so do `update`, `save`, `delete` and
    `destroy` on a saved entry.
20. Write a test that records one entry older than the retention period and one
    newer, calls the host's removal, and asserts only the newer one is left beside
    one new `Pruned` entry.

### Running support sessions

The steps below need the switch module the install local adds to the host's base
controller, the starter setting, the session time limit, and the banner in the
layout. If any is missing, hand that work to `access_trail-install` first.

21. Ask the developer where a staff member starts a session: which page offers it,
    how the staff member picks the person to act as and the account, and where
    they type the reason. Build that as its own page with its own form, posting to
    a host action.
22. In that host action, start the session with the controller method and redirect:
    ```ruby
    def create
      support_session = start_support_session(
        acted_as: User.find(params[:user_id]),
        account: Account.find(params[:account_id]),
        reason: params[:reason]
      )

      if support_session.persisted?
        redirect_to root_path
      else
        redirect_back_or_to root_path, alert: support_session.errors.full_messages.to_sentence
      end
    end
    ```
    - `acted_as:` — required. The person to act as, any object that responds to
      `to_global_id`.
    - `account:` — required. The account to act in, under the same rule.
    - `reason:` — required String. A blank reason refuses the start with the
      message `Reason can't be blank`.

    The staff member is `real_person`, and the request's address is recorded for
    them. A staff member the starter setting does not allow is refused with the
    message `<name> may not start a support session.`, and every start is refused
    while that setting is unset. A refused start returns an unsaved session with
    the message in `errors`, opens nothing and records nothing. A started session
    records a `Support sign-in started` entry with the reason as its detail.
23. Always redirect after a start. The new session is read from the next request
    on, so in the request that starts it `support_session` stays `nil` and
    `effective_person` is still the staff member.
24. Call the controller method only while someone is signed in, since it raises
    when `real_person` is `nil`. Starting while a session is already open leaves
    the earlier one open in the table, so call `end_support_session` before
    starting another.
25. Ask the developer which of the host's checks of who is signed in should follow
    the person acted as. Change each of those to `effective_person`, in
    controllers and views, and leave on `real_person` every check that must stay
    with the staff member, such as the check guarding the action that starts a
    session. The gem never changes the host's own sign-in method.
26. Ask the developer how the host picks the current account during a session. The
    gem does not change it. To follow the session's account, read it from the
    session:
    ```ruby
    GlobalID::Locator.locate(support_session.account_gid) if support_session
    ```
27. While a session is open, every request answered by a controller that has the
    switch module records a `Page opened` entry tied to the session, with the
    record type `Page`, the request path as the label and the request method as
    the detail. Add no recording of your own for page views during a session.
28. A session ends by itself when it is first read in a request after either of
    these holds:
    - It has been open longer than the session time limit. Its ended entry's detail
      is `Timed out`.
    - The starter setting no longer allows the staff member. Its ended entry's
      detail is `No longer allowed to start a support session`.

    In that request `support_session` is `nil`, `effective_person` is the staff
    member, and no `Page opened` entry is recorded for the page. Write no timer or
    check of your own to end a session.
29. End a session from host code with `end_support_session`. It ends the open
    session, records a `Support sign-in ended` entry with no detail, stops reading
    the session for the rest of the request, and does nothing when no session is
    open. The banner's End button already ends the session and redirects to `/`,
    so add a second end action only when the developer asks for one.
30. Outside a controller, such as in a console task or a job, use the module calls:
    ```ruby
    support_session = AccessTrail.start_support_session(staff: staff, acted_as: user, account: account, reason: "Reproduce a billing error", address: request.remote_ip)
    AccessTrail.end_support_session(support_session, address: request.remote_ip, detail: "Billing error reproduced")
    ```
    `staff:`, `acted_as:`, `account:` and `reason:` are required on the start, and
    `address:` may be left out on both calls. `detail:` on the end is optional and
    becomes the ended entry's detail. The start is refused the same way as in step
    22. It does not keep the session open across requests, so `support_session`,
    `effective_person` and the banner never see a session started this way. Ending
    a session that is already ended raises `ActiveRecord::ReadOnlyRecord`.
31. Read a session through `AccessTrail::SupportSession`:
    - `staff_gid`, `acted_as_gid` and `account_gid` — the stored global id Strings.
    - `staff_name`, `acted_as_name` and `account_name` — the names, from the same
      naming setting as entries, falling back to the global id when deleted.
    - `reason`, `started_at`, and `ended_at`, which is `nil` while it is open.

    Its pages opened are
    `AccessTrail::Entry.where(support_session_id: support_session.id, entry_type: "Page opened")`.
    How it ended is the detail of
    `AccessTrail::Entry.find_by(support_session_id: support_session.id, entry_type: "Support sign-in ended")`.
    The gem's own page for a session is at
    `access_trail.support_session_path(support_session)` and is shown only to trail
    readers.
32. Write a request test that signs in as an allowed staff member, starts a session,
    requests a host page, and asserts `effective_person` is the person acted as,
    one `Support sign-in started` entry exists and one `Page opened` entry exists
    for that page. Write one that a disallowed staff member's start opens nothing.
    Write one that travels past the session time limit, requests a page, and
    asserts the session has ended with the detail `Timed out`.

## Conventions

- Record through `AccessTrail.record`, `AccessTrail.record!` or
  `AccessTrail.record_export`, never through `AccessTrail::Entry.create` or `new`,
  so every entry is stored the same way.
- Remove entries only through `AccessTrail.prune` or the prune task the install
  local schedules. Entries cannot be changed or removed any other way, and every
  attempt raises `ActiveRecord::ReadOnlyRecord`. Never write code that tries.
- Start and end support sessions through the calls above, never through
  `AccessTrail::SupportSession.create` or `update`, and never by writing the Rails
  session key yourself, so every start, end and page is recorded.
- A started session is read-only apart from being ended once, and cannot be
  destroyed.
- Filter through `AccessTrail.entries`, never by rewriting its date or filter
  rules, so the host's export always holds what the trail page shows.
- A `nil` person or account raises, and so does a `nil` entry type. Record only
  where a signed-in person and an account are both known.
- `AccessTrail.record` raises on failure rather than returning `false`, and
  `AccessTrail.record!` raises `AccessTrail::NotRecordedError`. Ask the developer
  whether a failed recording should stop the access, as in step 3.
- Never sign the staff member out or in as the person acted as through the host's
  sign-in. A support session leaves the host's sign-in as it is.
- Adding the gem, the migrations, mounting the engine, the host settings including
  who may start a support session, the retention period and the session time
  limit, scheduling the prune task, adding the switch module to the base
  controller, rendering the banner, and the boot errors for an unset setting or a
  shortened retention period are out of scope here. Hand that work to
  `access_trail-install`.
