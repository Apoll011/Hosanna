import 'package:cookie_jar/cookie_jar.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hosanna/app/providers.dart';
import 'package:hosanna/app/settings_controller.dart';
import 'package:hosanna/core/db/database.dart';
import 'package:hosanna/core/db/tables.dart';
import 'package:hosanna/features/auth/domain/auth_controller.dart';
import 'package:hosanna/features/services/data/service_annotation_repository.dart';
import 'package:hosanna/features/services/data/service_notes_watch.dart';
import 'package:hosanna/features/services/presentation/minimal_leader_view_page.dart';
import 'package:hosanna/features/services/presentation/service_detail_page.dart';
import 'package:hosanna/features/services/presentation/service_order_page.dart';
import 'package:hosanna/features/services/presentation/widgets/service_notes_panel.dart';
import 'package:hosanna/features/songs/presentation/song_reader.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

class _FakeServiceNotesWatchController
    extends StateNotifier<ServiceNotesWatchState>
    with Fake
    implements ServiceNotesWatchController {
  _FakeServiceNotesWatchController()
    : super(const ServiceNotesWatchState(isLoading: false));

  @override
  void consumeIncoming() {}

  @override
  void markAllRead() {}
}

class _FakeServiceAnnotationRepository extends Fake
    implements ServiceAnnotationRepository {
  @override
  Future<Uint8List?> loadAnnotation({
    required String serviceId,
    required String songId,
  }) async => null;

  @override
  Future<RemoteAnnotation?> fetchRemoteAnnotation({
    required String serviceId,
    required String songId,
    bool preferServer = false,
  }) async => null;

  @override
  Future<void> saveAnnotation({
    required String serviceId,
    required String songId,
    required Uint8List bytes,
  }) async {}

  @override
  AnnotationSyncHandle subscribeToAnnotationUpdates({
    required String serviceId,
    required String songId,
    required void Function(RemoteAnnotation annotation) onRemoteUpdate,
  }) {
    return AnnotationSyncHandle(cancel: () async {});
  }

  @override
  Future<void> unsubscribe(AnnotationSyncHandle? handle) async {
    await handle?.cancel();
  }
}

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'settings.musicianMode': false,
      'settings.minimalLeaderView': true,
    });
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedService({bool withSong = false}) async {
    await db.into(db.services).insert(
      ServicesCompanion.insert(
        id: 'svc-1',
        name: 'Sunday Service',
        date: '2024-01-01T00:00:00Z',
        elements: Value([
          const ServiceElement(
            id: 'el-1',
            type: 'welcome',
            title: 'Welcome',
            content: 'Good morning church',
            position: 0,
          ),
          const ServiceElement(
            id: 'el-2',
            type: 'scripture',
            title: 'Scripture Reading',
            passage: 'Isaiah 40:31',
            content: 'Comfort ye my people',
            position: 1,
          ),
          if (withSong)
            const ServiceElement(
              id: 'el-3',
              type: 'song',
              title: 'Amazing Grace',
              songId: 'song-1',
              position: 2,
            ),
        ]),
        createdAt: '2024-01-01T00:00:00Z',
        updatedAt: '2024-01-01T00:00:00Z',
      ),
    );
    if (withSong) {
      await db.into(db.songs).insert(
        SongsCompanion.insert(
          id: 'song-1',
          title: 'Amazing Grace',
          artist: 'John Newton',
          content: '{key: G}\n[G]Amazing grace how sweet the sound',
          path: 'songs/amazing-grace',
          createdAt: '2024-01-01T00:00:00Z',
          updatedAt: '2024-01-01T00:00:00Z',
        ),
      );
    }
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    bool hostNav = false,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.push('/services/svc-1'),
                child: const Text('home'),
              ),
            ),
            bottomNavigationBar: hostNav
                ? NavigationBar(
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(LucideIcons.music),
                        label: 'Songs',
                      ),
                      NavigationDestination(
                        icon: Icon(LucideIcons.calendar),
                        label: 'Services',
                      ),
                    ],
                  )
                : null,
          ),
        ),
        GoRoute(
          path: '/services/:id',
          builder: (_, state) =>
              ServiceDetailPage(serviceId: state.pathParameters['id']!),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cookieJarProvider.overrideWithValue(CookieJar()),
          authSessionProvider.overrideWithValue(null),
          serviceAnnotationRepositoryProvider.overrideWithValue(
            _FakeServiceAnnotationRepository(),
          ),
          serviceNotesWatchProvider.overrideWith(
            (ref, serviceId) => _FakeServiceNotesWatchController(),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await pumpFrames(tester);
    await tester.tap(find.text('home'));
    await pumpFrames(tester);
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.idle();
    for (var i = 0; i < 5; i++) {
      await tester.pump(Duration.zero);
    }
  }

  test('minimal leader view defaults off and persists its preference', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = SettingsController(prefs);
    expect(controller.state.minimalLeaderView, isFalse);

    controller.setMinimalLeaderView(true);
    expect(controller.state.minimalLeaderView, isTrue);

    final restored = SettingsController(prefs);
    expect(restored.state.minimalLeaderView, isTrue);
  });

  testWidgets('opens on the first ordered element even when it is not a song', (
    tester,
  ) async {
    await seedService(withSong: true);
    await pumpApp(tester);

    expect(find.byType(MinimalLeaderViewPage), findsOneWidget);
    expect(find.text('Good morning church'), findsOneWidget);
    expect(find.text('1 / 3'), findsNWidgets(2));
    expect(find.text('Welcome'), findsWidgets);
    await disposeApp(tester);
  });

  testWidgets('navigates elements by next and previous without reordering', (
    tester,
  ) async {
    await seedService(withSong: true);
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Next'));
    await pumpFrames(tester);
    expect(find.text('Isaiah 40:31'), findsOneWidget);
    expect(find.text('2 / 3'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Next'));
    await pumpFrames(tester);
    expect(find.text('3 / 3'), findsWidgets);
    expect(find.byType(SongReader), findsOneWidget);

    await tester.tap(find.byTooltip('Back').last);
    await pumpFrames(tester);
    expect(find.text('2 / 3'), findsNWidgets(2));

    final row = await db.select(db.services).getSingle();
    expect(
      row.elements.map((e) => e.id).toList(),
      ['el-1', 'el-2', 'el-3'],
    );
    await disposeApp(tester);
  });

  testWidgets('shows only Elements and Notes tabs and hides host navigation', (
    tester,
  ) async {
    await seedService();
    await pumpApp(tester, hostNav: true);

    expect(find.byType(NavigationBar), findsOneWidget);
    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(nav.destinations.length, 2);
    expect(find.text('Elements'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Songs'), findsNothing);

    await tester.tap(find.byIcon(LucideIcons.stickyNote));
    await pumpFrames(tester);
    expect(find.byType(ServiceNotesPanel), findsOneWidget);
    expect(find.text('Whole service'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('Elements'));
    await pumpFrames(tester);
    expect(find.text('Good morning church'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('phone order list replaces content and returns to the viewer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.musicianMode': false,
      'settings.minimalLeaderView': true,
      'settings.serviceOrderSidePanel': true,
    });
    await seedService();
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Service Order'));
    await pumpFrames(tester);
    expect(
      find.byKey(const ValueKey('minimal-order-element-el-2')),
      findsOneWidget,
    );
    expect(find.text('Good morning church'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('minimal-order-element-el-2')));
    await pumpFrames(tester);
    expect(find.text('Comfort ye my people'), findsOneWidget);
    expect(find.text('2 / 2'), findsNWidgets(2));
    await disposeApp(tester);
  });

  testWidgets('phone hides the order entry when the side-panel setting is off', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.musicianMode': false,
      'settings.minimalLeaderView': true,
    });
    await seedService();
    await pumpApp(tester);

    expect(find.byTooltip('Service Order'), findsNothing);
    await tester.tap(find.text('Elements'));
    await pumpFrames(tester);
    expect(
      find.byKey(const ValueKey('minimal-order-element-el-2')),
      findsNothing,
    );
    expect(find.text('Good morning church'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('tablet keeps the order rail when the side-panel setting is on', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.musicianMode': false,
      'settings.minimalLeaderView': true,
      'settings.serviceOrderSidePanel': true,
    });
    await seedService();
    await pumpApp(tester, size: const Size(1000, 800));

    expect(find.byTooltip('Collapse order panel'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('minimal-order-element-el-2')));
    await pumpFrames(tester);
    expect(find.text('Comfort ye my people'), findsOneWidget);
    expect(find.text('2 / 2'), findsNWidgets(2));
    await disposeApp(tester);
  });

  testWidgets('service detail keeps complete view default and musician flow', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.musicianMode': false,
    });
    await seedService();
    await pumpApp(tester);
    expect(find.byType(ServiceOrderPage), findsOneWidget);
    expect(find.byType(MinimalLeaderViewPage), findsNothing);
    await disposeApp(tester);

    SharedPreferences.setMockInitialValues({
      'settings.musicianMode': true,
      'settings.minimalLeaderView': true,
    });
    await pumpApp(tester);
    expect(find.byType(MinimalLeaderViewPage), findsNothing);
    expect(find.byType(ServiceOrderPage), findsNothing);
    expect(find.byType(ServiceDetailPage), findsOneWidget);
    await disposeApp(tester);
  });
}
