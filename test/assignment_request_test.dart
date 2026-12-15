import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/features/agenda/domain/assignment_request.dart';

AssignmentRequest _request({
  required String eventId,
  required String eventDate,
  String eventTime = '10:00',
  AssignmentResponseStatus status = AssignmentResponseStatus.pending,
  String? responseAt,
  String responsibilityId = 'r1',
  String serviceName = 'Sunday service',
}) {
  return AssignmentRequest(
    eventId: eventId,
    eventTitle: 'Event $eventId',
    eventDate: eventDate,
    eventTime: eventTime,
    serviceId: 'service-1',
    serviceName: serviceName,
    responsibilityId: responsibilityId,
    responsibilityName: 'Vocals',
    responseStatus: status,
    responseAt: responseAt,
    createdAt: '2026-11-01T09:00:00.000Z',
    assignedByUserId: 'user-1',
    assignedByName: 'Ana',
  );
}

void main() {
  test('parses the assignment-request inbox payload', () {
    final request = AssignmentRequest.fromJson({
      'eventId': 'event-1',
      'eventTitle': 'Sunday worship',
      'eventDate': '2026-12-20',
      'eventTime': '10:30',
      'serviceId': 'service-1',
      'serviceName': 'Morning service',
      'responsibilityId': 'responsibility-1',
      'responsibilityName': 'Vocals',
      'responsibilityDescription': 'Lead the vocal team for the service.',
      'responseStatus': 'accepted',
      'responseAt': '2026-12-01T12:00:00.000Z',
      'createdAt': '2026-11-01T09:00:00.000Z',
      'assignedByUserId': 'user-1',
      'assignedByName': 'Ana Silva',
    });

    expect(request.eventId, 'event-1');
    expect(request.eventTitle, 'Sunday worship');
    expect(request.eventDate, '2026-12-20');
    expect(request.eventTime, '10:30');
    expect(request.serviceName, 'Morning service');
    expect(request.responsibilityName, 'Vocals');
    expect(
      request.responsibilityDescription,
      'Lead the vocal team for the service.',
    );
    expect(request.responseStatus, AssignmentResponseStatus.accepted);
    expect(request.responseAt, '2026-12-01T12:00:00.000Z');
    expect(request.assignedByName, 'Ana Silva');
    expect(request.key, 'event-1:responsibility-1');
  });

  test('missing responseStatus defaults to pending', () {
    final request = AssignmentRequest.fromJson({
      'eventId': 'event-1',
      'eventTitle': 'Sunday worship',
      'eventDate': '2026-12-20',
      'eventTime': '10:30',
      'responsibilityId': 'responsibility-1',
      'responsibilityName': 'Vocals',
      'createdAt': '2026-11-01T09:00:00.000Z',
    });

    expect(request.responseStatus, AssignmentResponseStatus.pending);
    expect(request.serviceName, isNull);
    expect(request.assignedByName, isNull);
  });

  test('pending requests are first by event date and time', () {
    final pending = pendingAssignmentRequests([
      _request(eventId: 'late', eventDate: '2026-12-25', eventTime: '18:00'),
      _request(
        eventId: 'done',
        eventDate: '2026-12-01',
        status: AssignmentResponseStatus.accepted,
        responseAt: '2026-11-20T10:00:00.000Z',
      ),
      _request(eventId: 'early', eventDate: '2026-12-20', eventTime: '09:00'),
    ]);

    expect(pending.map((request) => request.eventId), ['early', 'late']);
  });

  test('history keeps answered requests newest response first', () {
    final history = assignmentRequestHistory([
      _request(
        eventId: 'older',
        eventDate: '2026-12-01',
        status: AssignmentResponseStatus.declined,
        responseAt: '2026-11-20T10:00:00.000Z',
      ),
      _request(
        eventId: 'newer',
        eventDate: '2026-12-02',
        status: AssignmentResponseStatus.accepted,
        responseAt: '2026-11-22T10:00:00.000Z',
      ),
      _request(eventId: 'pending', eventDate: '2026-12-03'),
    ]);

    expect(history.map((request) => request.eventId), ['newer', 'older']);
  });
}
