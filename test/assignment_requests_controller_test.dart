import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/network/api_exception.dart';
import 'package:hosanna/features/assignments/data/assignment_request_repository.dart';
import 'package:hosanna/features/assignments/domain/assignment_request.dart';
import 'package:hosanna/features/assignments/domain/assignment_requests_controller.dart';

AssignmentRequest _request({
  String eventId = 'event-1',
  String responsibilityId = 'responsibility-1',
  AssignmentResponseStatus status = AssignmentResponseStatus.pending,
  String? responseAt,
}) {
  return AssignmentRequest(
    eventId: eventId,
    eventTitle: 'Sunday worship',
    eventDate: '2026-12-20',
    eventTime: '10:30',
    responsibilityId: responsibilityId,
    responsibilityName: 'Vocals',
    responseStatus: status,
    responseAt: responseAt,
    createdAt: '2026-11-01T09:00:00.000Z',
  );
}

class _FakeRepository implements AssignmentRequestRepository {
  _FakeRepository({this.requests = const [], this.respondError});

  List<AssignmentRequest> requests;
  Object? respondError;
  String? failResponsibilityId;
  Completer<AssignmentResponseStatus>? pendingResponse;
  final List<AssignmentResponseStatus> submitted = [];
  final List<String> calls = [];

  @override
  Future<List<AssignmentRequest>> list() async => requests;

  @override
  Future<AssignmentResponseStatus> respond({
    required String eventId,
    required String responsibilityId,
    required AssignmentResponseStatus responseStatus,
  }) async {
    calls.add('$eventId:$responsibilityId:${responseStatus.name}');
    submitted.add(responseStatus);
    if (respondError != null) throw respondError!;
    if (failResponsibilityId == responsibilityId) {
      throw ApiException(
        statusCode: 500,
        message: 'Server error',
        code: 'ERROR',
      );
    }
    final pending = pendingResponse;
    if (pending != null) return pending.future;
    return responseStatus;
  }
}

void main() {
  test('load fills the state with pending and history', () async {
    final repository = _FakeRepository(
      requests: [
        _request(eventId: 'pending'),
        _request(
          eventId: 'answered',
          status: AssignmentResponseStatus.accepted,
        ),
      ],
    );
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );

    await controller.load();

    expect(controller.state.hasLoaded, isTrue);
    expect(controller.state.isLoading, isFalse);
    expect(controller.state.pendingCount, 1);
    expect(controller.state.history, hasLength(1));
    expect(controller.state.pendingGroups, hasLength(1));
    expect(controller.state.historyGroups, hasLength(1));
    controller.dispose();
  });

  test('respond updates the request only after the API confirms', () async {
    final repository = _FakeRepository(requests: [_request()]);
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();
    final request = controller.state.requests.single;

    expect(controller.state.isResponding, isFalse);
    final persisted = await controller.respond(
      request,
      AssignmentResponseStatus.accepted,
    );

    expect(persisted, AssignmentResponseStatus.accepted);
    expect(repository.submitted, [AssignmentResponseStatus.accepted]);
    expect(
      controller.state.requests.single.responseStatus,
      AssignmentResponseStatus.accepted,
    );
    controller.dispose();
  });

  test('a failed response never shows the request as answered', () async {
    final repository = _FakeRepository(
      requests: [_request()],
      respondError: ApiException(
        statusCode: 409,
        message: 'Conflict',
        code: 'CONFLICT',
      ),
    );
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();

    await expectLater(
      controller.respond(
        controller.state.requests.single,
        AssignmentResponseStatus.declined,
      ),
      throwsA(isA<ApiException>()),
    );

    expect(
      controller.state.requests.single.responseStatus,
      AssignmentResponseStatus.pending,
    );
    expect(controller.state.isResponding, isFalse);
    controller.dispose();
  });

  test('a second tap cannot submit while a response is in flight', () async {
    final repository = _FakeRepository(requests: [_request()]);
    final gate = Completer<AssignmentResponseStatus>();
    repository.pendingResponse = gate;
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();
    final request = controller.state.requests.single;

    final first = controller.respond(
      request,
      AssignmentResponseStatus.accepted,
    );
    final second = await controller.respond(
      request,
      AssignmentResponseStatus.declined,
    );

    expect(repository.submitted, [AssignmentResponseStatus.accepted]);
    expect(second, isNull);
    gate.complete(AssignmentResponseStatus.accepted);
    await first;
    controller.dispose();
  });

  test('an already answered request is not submitted again', () async {
    final repository = _FakeRepository(
      requests: [_request(status: AssignmentResponseStatus.accepted)],
    );
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();

    final result = await controller.respond(
      controller.state.requests.single,
      AssignmentResponseStatus.declined,
    );

    expect(result, isNull);
    expect(repository.submitted, isEmpty);
    controller.dispose();
  });

  test('respondGroup answers every pending responsibility sequentially', () async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'r1'),
        _request(responsibilityId: 'r2'),
      ],
    );
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();
    final group = controller.state.pendingGroups.single;

    final result = await controller.respondGroup(
      group,
      AssignmentResponseStatus.accepted,
    );

    expect(result, isNotNull);
    expect(result!.answeredCount, 2);
    expect(result.remainingPendingCount, 0);
    expect(result.hasError, isFalse);
    expect(repository.calls, [
      'event-1:r1:accepted',
      'event-1:r2:accepted',
    ]);
    expect(
      controller.state.requests.every(
        (request) =>
            request.responseStatus == AssignmentResponseStatus.accepted,
      ),
      isTrue,
    );
    expect(controller.state.pendingGroups, isEmpty);
    controller.dispose();
  });

  test('respondGroup skips responsibilities that are already answered', () async {
    final repository = _FakeRepository(
      requests: [
        _request(
          responsibilityId: 'r1',
          status: AssignmentResponseStatus.accepted,
          responseAt: '2026-12-01T10:00:00.000Z',
        ),
        _request(responsibilityId: 'r2'),
      ],
    );
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();
    final group = controller.state.pendingGroups.single;

    final result = await controller.respondGroup(
      group,
      AssignmentResponseStatus.declined,
    );

    expect(result!.answeredCount, 1);
    expect(repository.calls, ['event-1:r2:declined']);
    expect(
      controller.state.requests
          .firstWhere((request) => request.responsibilityId == 'r1')
          .responseStatus,
      AssignmentResponseStatus.accepted,
    );
    controller.dispose();
  });

  test('respondGroup keeps confirmed writes when a later write fails', () async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'r1'),
        _request(responsibilityId: 'r2'),
      ],
    )..failResponsibilityId = 'r2';
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();
    final group = controller.state.pendingGroups.single;

    final result = await controller.respondGroup(
      group,
      AssignmentResponseStatus.accepted,
    );

    expect(result!.answeredCount, 1);
    expect(result.remainingPendingCount, 1);
    expect(result.hasError, isTrue);
    expect(controller.state.isResponding, isFalse);
    expect(
      controller.state.requests
          .firstWhere((request) => request.responsibilityId == 'r1')
          .responseStatus,
      AssignmentResponseStatus.accepted,
    );
    expect(
      controller.state.requests
          .firstWhere((request) => request.responsibilityId == 'r2')
          .responseStatus,
      AssignmentResponseStatus.pending,
    );
    controller.dispose();
  });

  test('respondGroup blocks duplicate submissions while in flight', () async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'r1'),
        _request(responsibilityId: 'r2'),
      ],
    );
    final gate = Completer<AssignmentResponseStatus>();
    repository.pendingResponse = gate;
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();
    final group = controller.state.pendingGroups.single;

    final first = controller.respondGroup(
      group,
      AssignmentResponseStatus.accepted,
    );
    final second = await controller.respondGroup(
      group,
      AssignmentResponseStatus.declined,
    );

    expect(second, isNull);
    expect(repository.calls, hasLength(1));
    expect(controller.state.isResponding, isTrue);
    gate.complete(AssignmentResponseStatus.accepted);
    await first;
    controller.dispose();
  });
}
