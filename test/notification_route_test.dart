import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/features/notifications/domain/notification_route.dart';

void main() {
  test('assignment.requested type opens the Requests tab', () {
    expect(
      notificationTapLocation({'type': 'assignment.requested'}),
      kAssignmentRequestsLocation,
    );
  });

  test('the Auth href opens the mobile Requests tab', () {
    expect(
      notificationTapLocation({'href': '/account/assignment-requests'}),
      kAssignmentRequestsLocation,
    );
  });

  test('absolute Auth URLs map their path to the mobile Requests tab', () {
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
      'description': 'You were assigned to Vocals',
    };

    expect(notificationTapLocation(data), kAssignmentRequestsLocation);
  });

  test('agenda event links map to the Flutter agenda routes', () {
    expect(notificationTapLocation({'href': '/events'}), '/agenda');
    expect(
      notificationTapLocation({'href': '/events/event-1'}),
      '/agenda/event-1',
    );
  });

  test('unknown payloads do not navigate', () {
    expect(notificationTapLocation(const {}), isNull);
    expect(notificationTapLocation({'type': 'something_new'}), isNull);
  });
}
