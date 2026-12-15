import 'dart:async';

import 'package:drift/native.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/config/app_config.dart';
import 'package:hosanna/core/db/database.dart';
import 'package:hosanna/core/network/api_exception.dart';
import 'package:hosanna/core/network/hosanna_api.dart';
import 'package:hosanna/core/sync/replication_engine.dart';
import 'package:hosanna/core/sync/sync_controller.dart';
import 'package:hosanna/features/agenda/data/assignment_request_repository.dart';
import 'package:hosanna/features/agenda/domain/assignment_request.dart';
import 'package:hosanna/features/agenda/domain/assignment_requests_controller.dart';
import 'package:hosanna/features/agenda/presentation/assignment_requests_page.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

AssignmentRequest _request({
  AssignmentResponseStatus status = AssignmentResponseStatus.pending,
  String? responseAt,
}) {
  return AssignmentRequest(
    eventId: 'event-1',
    eventTitle: 'Sunday worship',
    eventDate: '2026-12-20',
    eventTime: '10:30',
    serviceId: 'service-1',
    serviceName: 'Morning service',
    responsibilityId: 'resp-1',
    responsibilityName: 'Vocals',
    responsibilityDescription: 'Lead the vocal team.',
    responseStatus: status,
    responseAt: responseAt,
    createdAt: '2026-11-01T09:00:00.000Z',
    assignedByUserId: 'user-1',
    assignedByName: 'Ana Silva',
  );
}

class _FakeRepository implements AssignmentRequestRepository {
  _FakeRepository({required this.requests});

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

  Future<void> pumpPage(
    WidgetTester tester,
    _FakeRepository repository, {
    String? eventId = 'event-1',
    String? responsibilityId = 'resp-1',
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    final controller = AssignmentRequestsController(
      repository,
      autoLoad: false,
    );
    await controller.load();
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
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: AssignmentRequestsPage(
            focusEventId: eventId,
            focusResponsibilityId: responsibilityId,
          ),
        ),
      ),
    );
    await pumpFrames(tester, const Duration(milliseconds: 300));
  }

  testWidgets('focused request opens the assignment detail page', (
    tester,
  ) async {
    await pumpPage(tester, _FakeRepository(requests: [_request()]));

    expect(find.text('Assignment request'), findsOneWidget);
    expect(find.text("You've been assigned"), findsOneWidget);
    expect(
      find.text(
        'Ana Silva has invited you to take on a responsibility for a service.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sunday worship'), findsOneWidget);
    expect(find.text('Your assignment'), findsOneWidget);
    expect(find.text('Vocals'), findsOneWidget);
    expect(find.text('Lead the vocal team.'), findsOneWidget);
    expect(find.text('Service: Morning service'), findsOneWidget);
    expect(find.byIcon(LucideIcons.userPlus), findsOneWidget);
    expect(find.byIcon(LucideIcons.music), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsOneWidget);
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    expect(find.byIcon(LucideIcons.x), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing focus ids keep the request inbox list', (tester) async {
    await pumpPage(
      tester,
      _FakeRepository(requests: [_request()]),
      eventId: null,
      responsibilityId: null,
    );

    expect(find.text('Assignment requests'), findsOneWidget);
    expect(find.text('Awaiting your response'), findsOneWidget);
    expect(find.text("You've been assigned"), findsNothing);
  });

  testWidgets('answer stays pending until the API confirms', (tester) async {
    final repository = _FakeRepository(requests: [_request()]);
    final gate = Completer<AssignmentResponseStatus>();
    repository.pendingResponse = gate;
    await pumpPage(tester, repository);

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.widgetWithText(FilledButton, 'Saving…'), findsOneWidget);
    expect(find.text('You accepted this assignment.'), findsNothing);

    gate.complete(AssignmentResponseStatus.accepted);
    await pumpFrames(tester, const Duration(milliseconds: 300));

    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsNothing);
    expect(find.text('You accepted this assignment.'), findsOneWidget);
    expect(repository.submitted, [AssignmentResponseStatus.accepted]);
  });

  testWidgets('a 409 conflict refreshes the request and shows no actions', (
    tester,
  ) async {
    final repository = _FakeRepository(requests: [_request()])
      ..respondError = ApiException(
        statusCode: 409,
        message: 'Conflict',
        code: 'CONFLICT',
      );
    await pumpPage(tester, repository);
    repository.requests = [
      _request(
        status: AssignmentResponseStatus.declined,
        responseAt: '2026-12-01T10:00:00.000Z',
      ),
    ];

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await pumpFrames(tester, const Duration(milliseconds: 400));

    expect(
      find.text('This request was already answered. We refreshed the list.'),
      findsOneWidget,
    );
    expect(find.text('You declined this assignment.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsNothing);
  });

  testWidgets('answered request has no accept or decline buttons', (
    tester,
  ) async {
    await pumpPage(
      tester,
      _FakeRepository(
        requests: [
          _request(
            status: AssignmentResponseStatus.accepted,
            responseAt: '2026-12-01T10:00:00.000Z',
          ),
        ],
      ),
    );

    expect(find.text('You accepted this assignment.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsNothing);
  });

  testWidgets('a removed or unavailable request shows the unavailable state', (
    tester,
  ) async {
    await pumpPage(tester, _FakeRepository(requests: const []));

    expect(find.text('Assignment unavailable'), findsOneWidget);
    expect(find.text('View all requests'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Accept'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Decline'), findsNothing);
  });
}
