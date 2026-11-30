---
name: access_trail-info
description: Use to learn what access_trail offers — an append-only record of who accessed which record in a host Rails app, the trail page that lists it and narrows it by filters, the filtered entries a host can ask for to build its own export, recording that an export was made, who may read the trail, and the host settings it needs before the app will start.
tools: Read
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, who they acted as, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, narrows it by person, account, entry type and a date range, reads as a list on a phone screen, shows an Export link to the host's export address carrying its filters, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset, and a query that hands the host the same filtered entries the page shows, with each entry's names, and a call that records an export with the filters it used
---

This local explains access_trail and makes no changes.

## What access_trail is

access_trail is a Rails engine that keeps an append-only record of who accessed
which record in a host app. Each entry says who acted, who they acted as when
that was someone else, for which account, what type of access it was, which
record it was about and when it happened. Once an entry is saved it cannot be
changed.

Reach for it when a host app has to answer "who looked at or touched this, and
when" — for an audit, a client's question, or a compliance requirement. The gem
does not watch the app on its own. The host records an entry at each moment it
decides is worth recording, such as opening a record's page or downloading a
file.

The gem adds one page, the trail page, that lists every entry newest first and
can be narrowed by person, account, entry type and a date range. It is drawn
with keystone_ui, reads as a table on a desktop and as a list on a phone screen,
and is shown only to the people the host allows. The gem does not build an
export file itself. The host builds its own export, asks the gem for the same
filtered entries the page shows, and records that the export was made.

## Interface

This local declares no commands. The surface is split between the other two:

- **access_trail-install** owns adding the gem to a host: the gem line, copying
  its migration, mounting the trail page, the five required host settings, the
  optional export address, and the error raised when a required setting is
  unset.
- **access_trail-develop** owns writing code against the gem: recording an
  entry, asking for the filtered entries, picking the filters out of a request,
  recording an export, and reading a stored entry and its names.

## How to use it

- The gem is not in the host yet, the trail page is not mounted, the app refuses
  to start because a setting is unset, or the trail page should link to the
  host's export — use **access_trail-install**.
- The gem is installed and the work is recording access at a new moment,
  building an export of the trail, or reading what was recorded — use
  **access_trail-develop**.

## Conventions

- **Entry** — one recorded access. It holds the person, who they acted as, the
  account, the entry type, the record's type, public code and label, a short
  detail, the network address and the time it was saved. Only the person, the
  account and the entry type are required.
- **Append-only** — an entry is written once and never edited or removed through
  the gem.
- **Person and account** — stored by their global id rather than by a foreign
  key, so any model in the host can be either. The host's naming setting turns
  each back into a display name. When the person or account has been deleted,
  its stored global id is shown as the name, so the entry still reads and can
  still be filtered on.
- **Acted as** — the person whose identity was used, recorded only when it
  differs from the person who acted, such as an admin signed in as a customer.
- **Entry type** — a short label the host chooses for the type of access, such
  as `Viewed`. The gem does not fix the list, apart from `Exported`, which it
  uses for a recorded export.
- **Record type, public code and label** — how an entry names the record that
  was accessed. They are plain text copied in at the time of recording, so an
  entry still reads correctly after the record changes or is deleted. The code
  is the code the host shows people for that record. Never put a credential, a
  secret or a request body in the label or the detail.
- **Filters** — five query parameters that narrow the trail: `person` and
  `account` by global id, `entry_type`, and `from` and `to` as `YYYY-MM-DD`
  dates read in the app's time zone. A blank filter or a date that cannot be read
  narrows nothing. The page and the host's export read the same five, so the same
  parameters give the same entries.
- **Export address** — the address of the host's own export. When it is set, the
  trail page shows an Export link to it carrying the page's current filters.
  When it is not, the page shows no Export link.
- **Recorded export** — an `Exported` entry whose detail lists the filters the
  export used, or says `No filters`.
- **Reader** — a person the host's reader setting allows to see the trail page.
  Everyone else, including a visitor who is not signed in, gets not found rather
  than a refusal, so the page's existence is not revealed.
- **Host settings** — five required values: the controller the trail page
  inherits from, the method that returns the signed-in person, the layout, the
  reader rule, and how a person or account is named. The app will not boot
  while any of them is unset, and the error lists each one that is missing. The
  export address is a sixth, optional setting.
