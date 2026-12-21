import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hosanna/app/nav_branches.dart';
import 'package:hosanna/app/providers.dart';
import 'package:hosanna/app/router.dart';
import 'package:hosanna/core/auth/auth_session.dart';
import 'package:hosanna/core/auth/session_store.dart';
import 'package:hosanna/core/config/app_config.dart';
import 'package:hosanna/core/db/database.dart';
import 'package:hosanna/core/network/api_client.dart';
import 'package:hosanna/core/network/hosanna_api.dart';
import 'package:hosanna/core/permissions/permissions.dart';
import 'package:hosanna/core/sync/replication_engine.dart';
import 'package:hosanna/core/sync/sync_controller.dart';
import 'package:hosanna/features/assignments/data/assignment_request_repository.dart';
import 'package:hosanna/features/assignments/domain/assignment_request.dart';
import 'package:hosanna/features/auth/data/auth_repository.dart';
import 'package:hosanna/features/auth/domain/auth_controller.dart';
import 'package:hosanna/features/circle_of_fifths/presentation/circle_of_fifths_page.dart';
import 'package:hosanna/features/services/presentation/service_list_page.dart';
import 'package:hosanna/features/songs/presentation/song_library_page.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

/// Authenticated controller with an org, so the router lands on /songs.
class _TestAuthController extends AuthController {
  _TestAuthController()
    : super(
        AuthRepository(Dio()),
        SessionStore(),
        TokenStore(),
        AppConfig.instance,
      ) {
    const org = Organization(id: 'o1', name: 'Test Org', slug: 'test');
    state = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSession(
        user: const AuthUser(
          id: 'u1',
          name: 'Test User',
          email: 't@example.com',
        ),
        sessionToken: 'tok',
        organization: org,
      ),
      organization: org,
    );
  }
}

class _FakeAssignmentRepository implements AssignmentRequestRepository {
  const _FakeAssignmentRepository(this.requests);

  final List<AssignmentRequest> requests;

  @override
  Future<List<AssignmentRequest>> list() async => requests;

  @override
  Future<AssignmentResponseStatus> respond({
    required String eventId,
    required String responsibilityId,
    required AssignmentResponseStatus responseStatus,
  }) async => responseStatus;
}

/// Avoids network sync during widget tests (auth → syncAll on org ready).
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

  @override
  Future<void> resetForOrganizationSwitch({String? organizationId}) async {}

  @override
  Future<void> prepareOrganizationSwitch() async {}

  @override
  Future<void> clearLocalTenantState() async {}
}

void main() {
  late AppDatabase db;

  setUp(() {
    // Skip the post-login setup wizard so the shell lands on /songs.
    SharedPreferences.setMockInitialValues({'setup.completed': true});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Size logicalSize = const Size(390, 844),
    double textScaleFactor = 1,
    List<AppRole>? memberRoles,
    AssignmentRequestRepository? assignmentRepository,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = logicalSize;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cookieJarProvider.overrideWithValue(CookieJar()),
          authControllerProvider.overrideWith((ref) => _TestAuthController()),
          if (memberRoles != null)
            memberRolesProvider.overrideWith((ref) => memberRoles),
          if (assignmentRepository != null)
            assignmentRequestRepositoryProvider.overrideWithValue(
              assignmentRepository,
            ),
          syncControllerProvider.overrideWith(
            (ref) => _NoopSyncController(prefs, db),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            routerConfig: ref.watch(goRouterProvider),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScaleFactor)),
              child: child!,
            ),
          ),
        ),
      ),
    );
    await pumpFrames(tester, const Duration(seconds: 1));
  }

  /// Drop ProviderScope/Drift watchers and flush zero-duration cancel timers
  /// before the binding's end-of-test invariant check (runs before tearDown).
  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    // Drift schedules Timer.run on stream cancel; flush a few frames.
    await tester.idle();
    for (var i = 0; i < 5; i++) {
      await tester.pump(Duration.zero);
    }
  }

  testWidgets('navigation hides destinations without their permissions', (
    tester,
  ) async {
    await pumpApp(tester, memberRoles: const [AppRole.platformNotifier]);

    expect(find.text('Songs'), findsNothing);
    expect(find.text('Services'), findsNothing);

    await tester.tap(find.byIcon(LucideIcons.menu));
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('All songs'), findsWidgets);
    expect(find.text('Folders'), findsNothing);
    expect(find.text('Collections'), findsNothing);
    expect(find.text('Agenda'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('phone drawer shows tuner for a supported instrument', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(LucideIcons.menu));
    await pumpFrames(tester, const Duration(seconds: 1));
    expect(find.byIcon(LucideIcons.audioLines), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('phone: drawer tool item navigates to its shell branch', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(SongLibraryPage), findsOneWidget);

    // Open the drawer via the hamburger.
    await tester.tap(find.byIcon(LucideIcons.menu));
    await pumpFrames(tester, const Duration(seconds: 1));

    // Prefer icon — labels may be mid-animation / truncated in the drawer.
    final tool = find.byIcon(LucideIcons.disc);
    expect(tool, findsWidgets);
    await tester.ensureVisible(tool.first);
    await tester.tap(tool.first);
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.byType(CircleOfFifthsPage), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('tablet: sidebar tool item navigates to its shell branch', (
    tester,
  ) async {
    await pumpApp(tester, logicalSize: const Size(1280, 800));
    expect(find.byType(SongLibraryPage), findsOneWidget);

    final tool = find.byIcon(LucideIcons.disc);
    expect(tool, findsWidgets);
    await tester.ensureVisible(tool.first);
    await tester.tap(tool.first);
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.byType(CircleOfFifthsPage), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('settings list opens a dedicated reading route', (tester) async {
    await pumpApp(tester);
    final router = GoRouter.of(tester.element(find.byType(SongLibraryPage)));
    router.go('/settings');
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('Reading'), findsOneWidget);
    await tester.tap(find.text('Reading'));
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('Chord Notation'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('legacy settings tab query redirects to its category route', (
    tester,
  ) async {
    await pumpApp(tester);
    final router = GoRouter.of(tester.element(find.byType(SongLibraryPage)));
    router.go('/settings?tab=service');
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(router.routeInformationProvider.value.uri.path, '/settings/stage');
    expect(find.text('Services and stage'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('settings list fits a narrow screen with larger text', (
    tester,
  ) async {
    await pumpApp(
      tester,
      logicalSize: const Size(360, 800),
      textScaleFactor: 1.3,
    );
    final router = GoRouter.of(tester.element(find.byType(SongLibraryPage)));
    router.go('/settings');
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('Reading'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  testWidgets('non-musician lands on services, which leads the nav pill', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'setup.completed': true,
      'settings.musicianMode': false,
    });
    await pumpApp(tester);

    expect(find.byType(ServiceListPage), findsOneWidget);
    final services = tester.getCenter(
      find.byKey(ValueKey('shell-nav-$kServicesBranch')),
    );
    final songs = tester.getCenter(
      find.byKey(ValueKey('shell-nav-$kSongsBranch')),
    );
    expect(services.dx, lessThan(songs.dx));
    await disposeApp(tester);
  });

  testWidgets('non-musician drawer hides musician-only tools', (tester) async {
    SharedPreferences.setMockInitialValues({
      'setup.completed': true,
      'settings.musicianMode': false,
    });
    await pumpApp(tester, logicalSize: const Size(390, 1200));
    await tester.tap(find.byIcon(LucideIcons.menu));
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('All songs'), findsWidgets);
    expect(find.byIcon(LucideIcons.audioLines), findsOneWidget);
    expect(find.text('TOOLS'), findsOneWidget);
    expect(find.byIcon(LucideIcons.metronome), findsNothing);
    expect(find.byIcon(LucideIcons.disc), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('drawer opens assignments and agenda has no requests tab', (
    tester,
  ) async {
    await pumpApp(
      tester,
      assignmentRepository: _FakeAssignmentRepository([
        const AssignmentRequest(
          eventId: 'event-1',
          eventTitle: 'Ensaio Fim de Ano',
          eventDate: '2026-12-31',
          eventTime: '10:00',
          responsibilityId: 'resp-1',
          responsibilityName: 'Músicos',
          responseStatus: AssignmentResponseStatus.pending,
          createdAt: '2026-11-01T09:00:00.000Z',
        ),
      ]),
    );
    await tester.tap(find.byIcon(LucideIcons.menu));
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('Assignments'), findsOneWidget);
    await tester.tap(find.text('Assignments'));
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('Assignment requests'), findsOneWidget);
    expect(find.text('Ensaio Fim de Ano'), findsOneWidget);

    final router = GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    );
    router.go('/agenda');
    await pumpFrames(tester, const Duration(seconds: 1));

    expect(find.text('Agenda'), findsWidgets);
    expect(find.text('Requests'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('non-musician back returns to services', (tester) async {
    SharedPreferences.setMockInitialValues({
      'setup.completed': true,
      'settings.musicianMode': false,
    });
    await pumpApp(tester);
    final router = GoRouter.of(tester.element(find.byType(ServiceListPage)));
    router.go('/metronome');
    await pumpFrames(tester, const Duration(seconds: 1));
    expect(find.byType(ServiceListPage), findsNothing);

    await tester.binding.handlePopRoute();
    await pumpFrames(tester, const Duration(seconds: 1));
    expect(find.byType(ServiceListPage), findsOneWidget);
    await disposeApp(tester);
  });
}
