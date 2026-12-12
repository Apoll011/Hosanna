# Assignment requests in the app

The musician app mirrors the suite assignment acceptance workflow without adding
mobile-only state.

## Data path

- `GET /api/assignment-requests` lists the signed-in member's assignments for
  the active organization, including pending and answered rows.
- `POST /api/assignment-requests/:eventId/:responsibilityId/respond` submits
  `accepted` or `declined`.
- Responses are written by the API first. The Requests tab only changes a row
  after the API confirms, so a failed or conflicting write is never shown as
  accepted or declined.
- Replication stays the source of truth for events and services. After a
  response the app refreshes the request list and runs a normal sync so the
  event, service, and responsibility UI catch up.

## UI

- Agenda is split into an **Agenda** tab and a **Requests** tab.
- The Requests tab puts pending requests first, ordered by event date and time,
  with answered requests in a history section.
- Each card shows the responsibility, event title, date and time, linked
  service, assigner, response status, and when it was answered.
- Accept and Decline are explicit buttons. Both are disabled while a response
  is in flight.

## Notifications

`assignment.requested` notifications keep the suite href
`/account/assignment-requests`. The Flutter notification router maps that Auth
path, and the notification type, to `/agenda?tab=requests`. Background taps,
foreground local-notification taps, and cold-start taps all use the same
mapping. Other assignment hrefs such as `/events/:id` open the Flutter agenda
event page.
