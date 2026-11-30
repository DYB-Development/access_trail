---
name: access_trail-info
description: Use to learn what access_trail offers — an append-only record of who accessed which record in a host Rails app, the trail page that lists it and narrows it by filters, the filtered entries a host can ask for to build its own export, recording that an export was made, who may read the trail, support sessions in which a staff member acts as another person while their own sign-in stays in place and which end by themselves after a time limit, entries that cannot be changed or removed, pruning entries older than the retention period, a strict way to record that fails loudly, and the host settings it needs before the app will start.
tools: Read
scope: access trail — an append-only record of who accessed which record in a host Rails app, each entry naming the person, who they acted as, the account, the entry type, the record's type, public code and label, a short detail, the network address and the time, with people and accounts stored by global id, recorded by the host at the moments it chooses, and a mounted trail page drawn with keystone_ui that lists every entry newest first, narrows it by person, account, entry type and a date range, reads as a list on a phone screen, shows an Export link to the host's export address carrying its filters, is shown only to a person the host's reader setting allows and answers not found to everyone else, and a boot check that refuses to start the app while a host setting is unset, and a query that hands the host the same filtered entries the page shows, with each entry's names, and a call that records an export with the filters it used, and support sessions in which a staff member the host's starter setting allows acts as another person in an account while their own sign-in stays in place, through a switch module the host includes that tells the host who is signed in and who really is signed in, records the start, the end and each page opened, with a banner partial carrying an End button and a page for each session listing who, as whom, the account, the reason, the start, the end and each page opened, and a session that ends by itself on its next page once it is open past the host's time limit or the staff member may no longer start one, and entries that raise an error when anything tries to change or remove them, a prune task the host schedules that removes entries older than the retention period and writes an entry saying how many it removed, a retention period of one year that a host may lengthen and that refuses to boot when shortened, and a strict record call that raises an error when the entry could not be written
---

This local explains access_trail and makes no changes.

## What access_trail is

access_trail is a Rails engine that keeps an append-only record of who accessed
which record in a host app. Each entry says who acted, who they acted as when
that was someone else, for which account, what type of access it was, which
record it was about and when it happened. Once an entry is saved, any attempt to
change or remove it raises an error.

Reach for it when a host app has to answer "who looked at or touched this, and
when" — for an audit, a client's question, or a compliance requirement. The gem
does not watch the app on its own. The host records an entry at each moment it
decides is worth recording, such as opening a record's page or downloading a
file. Where losing an entry is not acceptable, the host can record in a strict
way that raises the gem's own error when the entry could not be written.

The gem adds a trail page that lists every entry newest first and can be
narrowed by person, account, entry type and a date range. It is drawn with
keystone_ui, reads as a table on a desktop and as a list on a phone screen, and
is shown only to the people the host allows. The gem does not build an export
file itself. The host builds its own export, asks the gem for the same filtered
entries the page shows, and records that the export was made.

The gem also runs support sessions. A staff member the host allows can act as
another person in an account, with a reason, while their own sign-in stays in
place. The session's start, its end and every page opened during it are
recorded in the trail, a banner with an End button shows while it is open, and
each session has its own page listing what happened in it. A session ends by
itself on its next page once it has been open past the host's time limit, or
once the staff member is no longer allowed to start one.

Entries are kept for a retention period, one year unless the host lengthens it.
A prune task the host schedules removes entries older than that period and
writes an entry saying how many it removed.

## Interface

This local declares no commands. The surface is split between the other two:

- **access_trail-install** owns adding the gem to a host: the gem line, copying
  its migrations, mounting the engine, the five required host settings, the
  optional export address, starter, retention and time limit settings,
  scheduling the prune task, including the switch module in the host's
  controllers, rendering the banner, and the errors raised at boot when a
  required setting is unset or the retention period is too short.
- **access_trail-develop** owns writing code against the gem: recording an
  entry, recording one strictly and the error that raises, pruning from code,
  asking for the filtered entries, picking the filters out of a request,
  recording an export, reading a stored entry and its names, starting and ending
  a support session, and asking who is signed in and who really is signed in.

## How to use it

- The gem is not in the host yet, the engine is not mounted, the app refuses to
  start because a setting is unset or the retention period is shorter than one
  year, the trail page should link to the host's export, the host is being set
  up to allow support sessions and show their banner, the retention period or
  the session time limit should change, or old entries should be pruned on a
  schedule — use **access_trail-install**.
- The gem is installed and the work is recording access at a new moment,
  choosing between plain and strict recording, building an export of the trail,
  reading what was recorded, building the screen where staff start a support
  session, or making the host's own code act for the right person during one —
  use **access_trail-develop**.

## Conventions

- **Entry** — one recorded access. It holds the person, who they acted as, the
  account, the entry type, the record's type, public code and label, a short
  detail, the network address and the time it was saved. Only the person, the
  account and the entry type are required.
- **Append-only** — an entry is written once. Editing, saving again, deleting or
  destroying a saved entry raises an error, and so does changing or removing
  entries in bulk. Pruning is the only way entries leave the trail.
- **Strict recording** — recording that raises the gem's own not-recorded error,
  carrying the reason, when the entry could not be written, so the host can
  stop the access it was about to allow.
- **Person and account** — stored by their global id rather than by a foreign
  key, so any model in the host can be either. The host's naming setting turns
  each back into a display name. When the person or account has been deleted,
  its stored global id is shown as the name, so the entry still reads and can
  still be filtered on.
- **Acted as** — the person whose identity was used, recorded only when it
  differs from the person who acted, such as staff in a support session.
- **Entry type** — a short label the host chooses for the type of access, such
  as `Viewed`. The gem does not fix the list, apart from the labels it writes
  itself: `Exported` for a recorded export, `Pruned` for a prune, and
  `Support sign-in started`, `Support sign-in ended` and `Page opened` for
  support sessions.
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
- **Retention period** — how long entries are kept, one year by default. A host
  may lengthen it, and the app will not boot when it is set shorter than one
  year.
- **Prune** — removes every entry older than the retention period and, in the
  same step, writes a `Pruned` entry whose detail says how many entries it
  removed and the period used. The prune task names itself as that entry's
  person and account, since no person ran it.
- **Reader** — a person the host's reader setting allows to see the trail page
  and each support session's page. Everyone else, including a visitor who is not
  signed in, gets not found rather than a refusal, so the pages' existence is
  not revealed.
- **Support session** — a period in which a staff member acts as another person
  in one account. It holds the staff member, the person acted as, the account,
  a required reason, the start and the end. An open session has no end, and once
  ended it cannot be changed. Only the staff member who started it sees it as
  open in their own browser session.
- **Starter** — the host's rule for which staff members may start a support
  session. While it is unset, nobody can start one, and a refused start comes
  back with an error naming the staff member.
- **Session time limit** — how long a support session may stay open, eight hours
  by default. On the first page the staff member opens after that, the session
  is ended with the detail `Timed out` and the page is answered as the staff
  member. A session whose staff member the starter no longer allows ends the
  same way, with the detail
  `No longer allowed to start a support session`.
- **Signed-in person and real person** — during an open support session the
  signed-in person is the one acted as, and the real person is the staff member.
  With no session open the two are the same. The host's own code decides which
  of the two each check uses.
- **Support session entries** — every entry written during a session names the
  staff member as the person, the person acted as, the session's account and the
  session itself. A `Page opened` entry is written after each request the
  host's controllers answer while the session is open, with the path as its label
  and the HTTP method as its detail.
- **Banner** — a warning that says who the staff member is signed in as and in
  which account, with an End button that ends the session and returns to the
  host's root page. It shows nothing when no session is open.
- **Support session page** — one page per session listing who, as whom, the
  account, the reason, the start, the end or `Open`, and each page opened with
  its method and time.
- **Host settings** — five required values: the controller the gem's pages
  inherit from, the method that returns the signed-in person, the layout, the
  reader rule, and how a person or account is named. The app will not boot
  while any of them is unset, and the error lists each one that is missing. The
  export address, the starter, the retention period and the session time limit
  are optional.
