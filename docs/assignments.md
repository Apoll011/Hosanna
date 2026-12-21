# Assignment requests

Assignment request management lives in the `assignments` feature, outside
Agenda. Members open it from the drawer/sidebar **Assignments** row (with a
pending count badge) or from the **Assignments** row in Settings. The Agenda
screen no longer has a Requests tab.

## Routes

- `/account/assignment-requests`: pending and history lists.
- `/account/assignment-requests/:eventId`: event-centric assignment detail.
- `/account/assignment-requests?eventId=...`: legacy query links render the
  same detail page.

The list uses a Pending/History switch. Pending shows events with at least one
unanswered responsibility. History shows fully answered events, newest response
first.

## Grouping

Requests are grouped by `eventId`. Responsibilities from the same event appear
in one card and one detail page. Different events stay separate even when title
and date match. An event with mixed responses stays in Pending and shows each
responsibility's status; it moves to History only after every responsibility is
answered.

## Responses and API

The suite API exposes one response endpoint per
`(eventId, responsibilityId)`. No backend contract changes were made. The
controller submits a grouped response sequentially, because the API guards each
write with the event's `updatedAt`. Confirmed writes stay applied if a later
write fails. Duplicate submissions are blocked while a group response is in
flight. Conflicts reload the list and keep the detail page actionable when
responsibilities remain pending.

## Notifications

`notificationTapLocation` checks assignment payloads before generic links, so
`eventId` in the push data opens the event detail even when the payload `href`
points at the request list. Cold-start, background, and foreground notifications
all share this mapping. Old notifications for answered or removed requests open
the detail page in its answered or unavailable state.
