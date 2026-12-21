import 'dart:async';

import 'package:drift/native.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hosanna/core/config/app_config.dart';
import 'package:hosanna/core/db/database.dart';
import 'package:hosanna/core/network/api_exception.dart';
import 'package:hosanna/core/network/hosanna_api.dart';
import 'package:hosanna/core/sync/replication_engine.dart';
import 'package:hosanna/core/sync/sync_controller.dart';
import 'package:hosanna/features/assignments/data/assignment_request_repository.dart';
import 'package:hosanna/features/assignments/domain/assignment_request.dart';
import 'package:hosanna/features/assignments/domain/assignment_requests_controller.dart';
import 'package:hosanna/features/assignments/presentation/assignment_request_detail.dart';
import 'package:hosanna/features/assignments/presentation/assignment_requests_page.dart';
import 'package:hosanna/features/notifications/domain/notification_route.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

AssignmentRequest _request({
  String eventId = 'event-1',
  String eventTitle = 'Ensaio Fim de Ano',
  String eventDate = '2026-12-31',
  String eventTime = '10:00',
  String responsibilityId = 'resp-1',
  String responsibilityName = 'Músicos',
  String? responsibilityDescription = 'Lead the music team.',
  AssignmentResponseStatus status = AssignmentResponseStatus.pending,
  String? responseAt,
  String? assignedByName = 'Tiago Inês',
  String? serviceName = 'Morning service',
}) {
  return AssignmentRequest(
    eventId: eventId,
    eventTitle: eventTitle,
    eventDate: eventDate,
    eventTime: eventTime,
    serviceId: 'service-$eventId',
    serviceName: serviceName,
    responsibilityId: responsibilityId,
    responsibilityName: responsibilityName,
    responsibilityDescription: responsibilityDescription,
    responseStatus: status,
    responseAt: responseAt,
    createdAt: '2026-11-01T09:00:00.000Z',
    assignedByUserId: assignedByName == null ? null : 'user-1',
    assignedByName: assignedByName,
  );
}

class _FakeRepository implements AssignmentRequestRepository {
  _FakeRepository({required this.requests, this.listError});

  List<AssignmentRequest> requests;
  Object? listError;
  Object? respondError;
  String? failResponsibilityId;
  Completer<AssignmentResponseStatus>? pendingResponse;
  final List<AssignmentResponseStatus> submitted = [];
  final List<String> calls = [];

  @override
  Future<List<AssignmentRequest>> list() async {
    if (listError != null) throw listError!;
    return requests;
  }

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
    final persisted = pending == null ? responseStatus : await pending.future;
    requests = [
      for (final request in requests)
        if (request.eventId == eventId &&
            request.responsibilityId == responsibilityId)
          request.copyWith(
            responseStatus: persisted,
            responseAt: DateTime.now().toUtc().toIso8601String(),
          )
        else
          request,
    ];
    return persisted;
  }
}

class _NoopSyncController extends SyncController {
  _NoopSyncController(SharedPreferences prefs, AppDatabase db)
    : super(
        ReplicationEngine(
          api: HosannaApi.fromSharedDio(Dio(), config: AppConfig.instance),
          prefs: prefs,
          adapters: const [],
        ),
        prefs,
        db,
        () async {},
      );

  @override
  Future<void> syncAll({String? organizationId}) async {}
}

void main() {
  late AppDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<AssignmentRequestsController> pumpApp(
    WidgetTester tester,
    _FakeRepository repository, {
    String location = kAssignmentRequestsLocation,
    bool loadController = true,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    if (loadController) await controller.load();
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/songs',
          builder: (_, _) => const Scaffold(body: Text('Home')),
        ),
        GoRoute(
          path: kAssignmentRequestsLocation,
          builder: (_, _) => const AssignmentRequestsPage(),
          routes: [
            GoRoute(
              path: ':eventId',
              builder: (_, state) =>
                  AssignmentRequestDetailPage(eventId: state.pathParameters['eventId']!),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          assignmentRequestsControllerProvider.overrideWith(
            (ref) => controller,
          ),
          syncControllerProvider.overrideWith(
            (ref) => _NoopSyncController(prefs, db),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
    await pumpFrames(tester, const Duration(milliseconds: 300));
    return controller;
  }

  testWidgets('detail shows one event with every assigned responsibility', (
    tester,
  ) async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'resp-1', responsibilityName: 'Músicos'),
        _request(responsibilityId: 'resp-2', responsibilityName: 'Bem-vindos'),
        _request(
          eventId: 'event-2',
          eventTitle: 'Other Event',
          responsibilityId: 'resp-3',
          responsibilityName: 'Outro',
        ),
      ],
    );
    await pumpApp(
      tester,
      repository,
      location: '$kAssignmentRequestsLocation/event-1',
    );

    expect(find.text('Assignment request'), findsOneWidget);
    expect(find.text('Ensaio Fim de Ano'), findsOneWidget);
    expect(find.text('Músicos'), findsOneWidget);
    expect(find.text('Bem-vindos'), findsOneWidget);
    expect(find.text('Other Event'), findsNothing);
    expect(find.text('Outro'), findsNothing);
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('Service: Morning service'), findsOneWidget);
    expect(find.text('Assigned by Tiago Inês'), findsOneWidget);
    expect(find.byIcon(LucideIcons.music), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('accepting the detail responds to every pending responsibility', (
    tester,
  ) async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'r1'),
        _request(responsibilityId: 'r2'),
      ],
    );
    final controller = await pumpApp(
      tester,
      repository,
      location: '$kAssignmentRequestsLocation/event-1',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await pumpFrames(tester, const Duration(milliseconds: 500));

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
    expect(find.text('Assignment requests'), findsOneWidget);
    expect(find.text('You accepted these responsibilities.'), findsOneWidget);
  });

  testWidgets('declining the detail responds to every pending responsibility', (
    tester,
  ) async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'r1'),
        _request(responsibilityId: 'r2'),
      ],
    );
    final controller = await pumpApp(
      tester,
      repository,
      location: '$kAssignmentRequestsLocation/event-1',
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Decline'));
    await pumpFrames(tester, const Duration(milliseconds: 500));

    expect(repository.calls, [
      'event-1:r1:declined',
      'event-1:r2:declined',
    ]);
    expect(
      controller.state.requests.every(
        (request) =>
            request.responseStatus == AssignmentResponseStatus.declined,
      ),
      isTrue,
    );
    expect(find.text('Assignment requests'), findsOneWidget);
    expect(find.text('You declined these responsibilities.'), findsOneWidget);
  });

  testWidgets('mixed group accepts only pending responsibilities', (
    tester,
  ) async {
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
    await pumpApp(
      tester,
      repository,
      location: '$kAssignmentRequestsLocation/event-1',
    );

    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Awaiting response'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await pumpFrames(tester, const Duration(milliseconds: 500));

    expect(repository.calls, ['event-1:r2:accepted']);
  });

  testWidgets('accept button prevents duplicate submissions while saving', (
    tester,
  ) async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'r1'),
        _request(responsibilityId: 'r2'),
      ],
    );
    final gate = Completer<AssignmentResponseStatus>();
    repository.pendingResponse = gate;
    final controller = await pumpApp(
      tester,
      repository,
      location: '$kAssignmentRequestsLocation/event-1',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Saving…'), findsOneWidget);
    expect(
      controller.state.requests.any((request) => !request.responseStatus.isPending),
      isFalse,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Saving…'));
    await tester.pump();
    expect(repository.calls, hasLength(1));

    gate.complete(AssignmentResponseStatus.accepted);
    await pumpFrames(tester, const Duration(milliseconds: 500));
    expect(repository.calls, [
      'event-1:r1:accepted',
      'event-1:r2:accepted',
    ]);
  });

  testWidgets('partial failure keeps confirmed state and allows retry', (
    tester,
  ) async {
    final repository = _FakeRepository(
      requests: [
        _request(responsibilityId: 'r1'),
        _request(responsibilityId: 'r2'),
      ],
    )..failResponsibilityId = 'r2';
    final controller = await pumpApp(
      tester,
      repository,
      location: '$kAssignmentRequestsLocation/event-1',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await pumpFrames(tester, const Duration(milliseconds: 500));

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
    expect(
      find.text(
        'Some responses were saved. Please try again for the remaining responsibilities.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'Accept'), findsOneWidget);

    repository.failResponsibilityId = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await pumpFrames(tester, const Duration(milliseconds: 500));

    expect(repository.calls, [
      'event-1:r1:accepted',
      'event-1:r2:accepted',
      'event-1:r2:accepted',
    ]);
    expect(find.text('Assignment requests'), findsOneWidget);
  });

  testWidgets('answered detail hides actions and shows confirmation', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _FakeRepository(
        requests: [
          _request(
            responsibilityId: 'r1',
            status: AssignmentResponseStatus.accepted,
            responseAt: '2026-12-01T10:00:00.000Z',
          ),
          _request(
            responsibilityId: 'r2',
            responsibilityName: 'Bem-vindos',
            status: AssignmentResponseStatus.accepted,
            responseAt: '2026-12-01T10:05:00.000Z',
          ),
        ],
      ),
      location: '$kAssignmentRequestsLocation/event-1',
    );

    expect(find.text('You accepted these responsibilities.'), findsOneWidget);
    expect(find.textContaining('Responded on'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsNothing);
  });

  testWidgets('unavailable request shows a clear state and returns to list', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _FakeRepository(requests: const []),
      location: '$kAssignmentRequestsLocation/missing-event',
    );

    expect(find.text('Assignment unavailable'), findsOneWidget);
    expect(find.text('View all requests'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsNothing);

    await tester.tap(find.text('View all requests'));
    await pumpFrames(tester, const Duration(milliseconds: 400));
    expect(find.text('Assignment requests'), findsOneWidget);
  });

  testWidgets('detail shows a loading state', (tester) async {
    await pumpApp(
      tester,
      _FakeRepository(requests: const []),
      location: '$kAssignmentRequestsLocation/event-1',
      loadController: false,
    );
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('detail shows an error state with retry', (tester) async {
    await pumpApp(
      tester,
      _FakeRepository(
        requests: const [],
        listError: ApiException(
          statusCode: 500,
          message: 'Server error',
          code: 'ERROR',
        ),
      ),
      location: '$kAssignmentRequestsLocation/event-1',
    );
    expect(find.text('Could not load requests'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('pending list renders grouped event cards', (tester) async {
    await pumpApp(
      tester,
      _FakeRepository(
        requests: [
          _request(responsibilityId: 'r1', responsibilityName: 'Músicos'),
          _request(responsibilityId: 'r2', responsibilityName: 'Bem-vindos'),
          _request(
            eventId: 'event-2',
            eventTitle: 'Culto de Domingo',
            eventDate: '2027-01-03',
            responsibilityId: 'r3',
            responsibilityName: 'Som',
          ),
        ],
      ),
    );

    expect(find.text('Assignment requests'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Ensaio Fim de Ano'), findsOneWidget);
    expect(find.text('Culto de Domingo'), findsOneWidget);
    expect(find.text('Músicos'), findsOneWidget);
    expect(find.text('Bem-vindos'), findsOneWidget);
    expect(find.text('Som'), findsOneWidget);
    expect(find.text('Awaiting response'), findsNWidgets(2));
    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);

    await tester.tap(find.text('Ensaio Fim de Ano'));
    await pumpFrames(tester, const Duration(milliseconds: 400));

    expect(find.text('Assignment request'), findsOneWidget);
    expect(find.text('Músicos'), findsOneWidget);
    expect(find.text('Bem-vindos'), findsOneWidget);
    expect(find.text('Culto de Domingo'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsOneWidget);
  });

  testWidgets('history tab renders answered groups with status and date', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _FakeRepository(
        requests: [
          _request(
            eventId: 'event-1',
            eventTitle: 'Ensaio Fim de Ano',
            responsibilityId: 'r1',
            status: AssignmentResponseStatus.accepted,
            responseAt: '2026-12-01T10:00:00.000Z',
          ),
          _request(
            eventId: 'event-2',
            eventTitle: 'Culto de Domingo',
            eventDate: '2027-01-03',
            responsibilityId: 'r3',
            responsibilityName: 'Som',
            status: AssignmentResponseStatus.accepted,
            responseAt: '2026-12-02T10:00:00.000Z',
          ),
          _request(
            eventId: 'event-2',
            eventTitle: 'Culto de Domingo',
            eventDate: '2027-01-03',
            responsibilityId: 'r4',
            responsibilityName: 'Projeção',
            status: AssignmentResponseStatus.declined,
            responseAt: '2026-12-02T10:05:00.000Z',
          ),
        ],
      ),
    );

    await tester.tap(find.text('History'));
    await pumpFrames(tester, const Duration(milliseconds: 300));

    expect(find.text('Ensaio Fim de Ano'), findsOneWidget);
    expect(find.text('Culto de Domingo'), findsOneWidget);
    expect(find.text('Som'), findsOneWidget);
    expect(find.text('Projeção'), findsOneWidget);
    expect(find.text('Accepted'), findsWidgets);
    expect(find.text('Declined'), findsOneWidget);
    expect(find.text('Mixed'), findsOneWidget);
    expect(find.textContaining('Responded on'), findsNWidgets(2));
  });

  testWidgets('empty list shows the no requests state', (tester) async {
    await pumpApp(tester, _FakeRepository(requests: const []));
    expect(find.text('No requests'), findsOneWidget);
  });

  testWidgets('empty history shows the history empty state', (tester) async {
    await pumpApp(tester, _FakeRepository(requests: [_request()]));
    await tester.tap(find.text('History'));
    await pumpFrames(tester, const Duration(milliseconds: 300));
    expect(find.text('No history yet'), findsOneWidget);
    expect(
      find.text('Accepted and declined requests appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('list shows a loading state', (tester) async {
    await pumpApp(
      tester,
      _FakeRepository(requests: const []),
      loadController: false,
    );
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('list shows an error state with retry', (tester) async {
    await pumpApp(
      tester,
      _FakeRepository(
        requests: const [],
        listError: ApiException(
          statusCode: 500,
          message: 'Server error',
          code: 'ERROR',
        ),
      ),
    );
    expect(find.text('Could not load requests'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('notification deep link opens the event detail directly', (
    tester,
  ) async {
    final location = notificationTapLocation({
      'type': 'assignment.requested',
      'eventId': 'event-1',
      'href': '/account/assignment-requests',
    });
    expect(location, '$kAssignmentRequestsLocation/event-1');

    await pumpApp(
      tester,
      _FakeRepository(
        requests: [
          _request(responsibilityId: 'r1', responsibilityName: 'Músicos'),
          _request(responsibilityId: 'r2', responsibilityName: 'Bem-vindos'),
        ],
      ),
      location: location!,
    );

    expect(find.text('Ensaio Fim de Ano'), findsOneWidget);
    expect(find.text('Músicos'), findsOneWidget);
    expect(find.text('Bem-vindos'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);
  });

  testWidgets('old notification for an answered request is not actionable', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _FakeRepository(
        requests: [
          _request(
            responsibilityId: 'r1',
            status: AssignmentResponseStatus.accepted,
            responseAt: '2026-12-01T10:00:00.000Z',
          ),
        ],
      ),
      location: '$kAssignmentRequestsLocation/event-1',
    );

    expect(find.text('Ensaio Fim de Ano'), findsOneWidget);
    expect(find.text('You accepted this assignment.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsNothing);
  });
}
