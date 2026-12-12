import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/network/api_exception.dart';
import 'package:hosanna/features/agenda/data/assignment_request_repository.dart';
import 'package:hosanna/features/agenda/domain/assignment_request.dart';
import 'package:hosanna/features/agenda/domain/assignment_requests_controller.dart';

AssignmentRequest _request({
  String eventId = 'event-1',
  AssignmentResponseStatus status = AssignmentResponseStatus.pending,
}) {
  return AssignmentRequest(
    eventId: eventId,
    eventTitle: 'Sunday worship',
    eventDate: '2026-12-20',
    eventTime: '10:30',
    responsibilityId: 'responsibility-1',
    responsibilityName: 'Vocals',
    responseStatus: status,
    createdAt: '2026-11-01T09:00:00.000Z',
  );
}

class _FakeRepository implements AssignmentRequestRepository {
  _FakeRepository({this.requests = const [], this.respondError});

  List<AssignmentRequest> requests;
  Object? respondError;
  Completer<AssignmentResponseStatus>? pendingResponse;
  final List<AssignmentResponseStatus> submitted = [];

  @override
  Future<List<AssignmentRequest>> list() async => requests;

  @override
  Future<AssignmentResponseStatus> respond({
    required String eventId,
    required String responsibilityId,
    required AssignmentResponseStatus responseStatus,
  }) async {
    submitted.add(responseStatus);
    if (respondError != null) throw respondError!;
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
}
