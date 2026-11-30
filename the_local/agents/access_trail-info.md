---
name: access_trail-info
description: Use to learn what access_trail offers — an append-only record of who accessed which record in a host Rails app, the trail page that lists it, who may read that page, and the host settings it needs before the app will start.
tools: Read
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, reads as a list on a phone screen, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset
---

This local explains access_trail and makes no changes.

## What access_trail is

access_trail is a Rails engine that keeps an append-only record of who accessed
which record in a host app. Each entry says who acted, for which account, what
type of access it was, which record it was about and when it happened. Once an
entry is saved it cannot be changed.

Reach for it when a host app has to answer "who looked at or touched this, and
when" — for an audit, a client's question, or a compliance requirement. The gem
does not watch the app on its own. The host records an entry at each moment it
decides is worth recording, such as opening a record's page or downloading a
file.

The gem also adds one page, the trail page, that lists every entry newest first.
It is drawn with keystone_ui, reads as a table on a desktop and as a list on a
phone screen, and is shown only to the people the host allows.

## Interface

This local declares no commands. The surface is split between the other two:

- **access_trail-install** owns adding the gem to a host: the gem line, copying
  its migration, mounting the trail page, and the five host settings it needs.
- **access_trail-develop** owns writing code against the gem: recording an entry
  from the host, and reading the stored entries.

## How to use it

- The gem is not in the host yet, the trail page is not mounted, or the app
  refuses to start because a setting is unset — use **access_trail-install**.
- The gem is installed and the work is recording access at a new moment, or
  reading what was recorded — use **access_trail-develop**.

## Conventions

- **Entry** — one recorded access. It holds the person, the account, the entry
  type, the record's type, public code and label, a short detail, the network
  address and the time it was saved. Only the person, the account and the entry
  type are required.
- **Append-only** — an entry is written once and never edited or removed through
  the gem.
- **Person and account** — stored by their global id rather than by a foreign
  key, so any model in the host can be either. The trail page turns each back
  into a display name with a host setting.
- **Entry type** — a short label the host chooses for the type of access, such
  as a view or a download. The gem does not fix the list.
- **Record type, public code and label** — how an entry names the record that
  was accessed. They are plain text copied in at the time of recording, so an
  entry still reads correctly after the record changes or is deleted. The code
  is the code the host shows people for that record.
- **Reader** — a person the host's reader setting allows to see the trail page.
  Everyone else, including a visitor who is not signed in, gets not found rather
  than a refusal, so the page's existence is not revealed.
- **Host settings** — five values the host sets: the controller the trail page
  inherits from, the method that returns the signed-in person, the layout, the
  reader rule, and how a person or account is named. The app will not boot
  while any of them is unset, and the error lists each one that is missing.
