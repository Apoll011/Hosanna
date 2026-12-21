import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/features/notifications/domain/notification_route.dart';

void main() {
  test('assignment.requested type opens the dedicated inbox', () {
    expect(
      notificationTapLocation({'type': 'assignment.requested'}),
      kAssignmentRequestsLocation,
    );
  });

  test('assignment.requested opens the event detail and keeps focus ids', () {
    expect(
      notificationTapLocation({
        'type': 'assignment.requested',
        'eventId': 'event-1',
        'responsibilityId': 'resp-1',
      }),
      '/account/assignment-requests/event-1?responsibilityId=resp-1',
    );
  });

  test('push payload with a list href still opens the event detail from data', () {
    expect(
      notificationTapLocation({
        'type': 'assignment.requested',
        'eventId': 'event-1',
        'href': '/account/assignment-requests',
      }),
      '/account/assignment-requests/event-1',
    );
  });

  test('the Auth href opens the dedicated inbox', () {
    expect(
      notificationTapLocation({'href': '/account/assignment-requests'}),
      kAssignmentRequestsLocation,
    );
  });

  test('the Auth href query event id opens the event detail', () {
    expect(
      notificationTapLocation({
        'href': '/account/assignment-requests?eventId=event-1',
      }),
      '/account/assignment-requests/event-1',
    );
  });

  test('the Auth event detail href maps to the detail route', () {
    expect(
      notificationTapLocation({
        'href': '/account/assignment-requests/event-1',
      }),
      '/account/assignment-requests/event-1',
    );
  });

  test('absolute Auth URLs map their path to the dedicated inbox', () {
    expect(
      notificationTapLocation({
        'url': 'https://auth.hosanna.live/account/assignment-requests',
      }),
      kAssignmentRequestsLocation,
    );
  });

  test('cold-start payload resolves through the same mapping', () {
    final data = <String, dynamic>{
      'type': 'assignment.requested',
      'href': '/account/assignment-requests',
      'eventId': 'event-1',
      'description': 'You were assigned to Vocals',
    };

    expect(
      notificationTapLocation(data),
      '/account/assignment-requests/event-1',
    );
  });

  test(
    'assignment.removed opens the events agenda without request actions',
    () {
      expect(
        notificationTapLocation({
          'type': 'assignment_removed',
          'eventId': 'event-1',
          'responsibilityId': 'resp-1',
        }),
        '/agenda',
      );
      expect(
        notificationTapLocation({
          'type': 'assignment.removed',
          'href': 'https://auth.hosanna.live/grace/events',
        }),
        '/agenda',
      );
    },
  );

  test('organization events href for removals maps to the Flutter agenda', () {
    expect(
      notificationTapLocation({
        'type': 'assignment_removed',
        'href': '/grace/events',
        'eventId': 'event-1',
        'responsibilityId': 'resp-1',
      }),
      '/agenda',
    );
  });

  test('agenda event links map to the Flutter agenda routes', () {
    expect(notificationTapLocation({'href': '/events'}), '/agenda');
    expect(
      notificationTapLocation({'href': '/events/event-1'}),
      '/agenda/event-1',
    );
  });

  test('organization-scoped Studio links map to the Flutter agenda routes', () {
    expect(notificationTapLocation({'href': '/grace/events'}), '/agenda');
    expect(
      notificationTapLocation({'href': '/grace/events/event-1'}),
      '/agenda/event-1',
    );
    expect(
      notificationTapLocation({
        'url': 'https://studio.hosanna.live/grace/events/event-1',
      }),
      '/agenda/event-1',
    );
  });

  test('unknown organization-scoped paths do not navigate', () {
    expect(notificationTapLocation({'href': '/grace/unknown'}), isNull);
    expect(
      notificationTapLocation({
        'url': 'https://studio.hosanna.live/grace/services',
      }),
      isNull,
    );
  });

  test('a bare root link does not navigate to an unregistered route', () {
    expect(notificationTapLocation({'href': '/'}), isNull);
    expect(
      notificationTapLocation({'url': 'https://studio.hosanna.live/'}),
      isNull,
    );
  });

  test('unknown payloads do not navigate', () {
    expect(notificationTapLocation(const {}), isNull);
    expect(notificationTapLocation({'type': 'something_new'}), isNull);
  });
}
