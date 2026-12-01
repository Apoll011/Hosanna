import 'package:cookie_jar/cookie_jar.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/app/providers.dart';
import 'package:hosanna/core/db/database.dart';
import 'package:hosanna/features/songs/domain/library_controller.dart';
import 'package:hosanna/features/songs/presentation/song_library_page.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedSong({
    required String id,
    required String title,
    String artist = 'Artist',
    String content = '',
    List<String> tags = const [],
    String? folderId,
    int? songNumber,
    String createdAt = '2024-01-01T00:00:00Z',
    String updatedAt = '2024-01-01T00:00:00Z',
  }) async {
    await db
        .into(db.songs)
        .insert(
          SongsCompanion.insert(
            id: id,
            title: title,
            artist: artist,
            content: content,
            path: 'songs/$id',
            tags: Value(tags),
            folderId: Value(folderId),
            songNumber: Value(songNumber),
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        );
  }

  Future<void> seedFolder({required String id, required String name}) async {
    await db
        .into(db.folders)
        .insert(
          FoldersCompanion.insert(
            id: id,
            name: name,
            createdAt: '2024-01-01T00:00:00Z',
            updatedAt: '2024-01-01T00:00:00Z',
          ),
        );
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.idle();
    for (var i = 0; i < 5; i++) {
      await tester.pump(Duration.zero);
    }
  }

  Future<void> pumpLibrary(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          cookieJarProvider.overrideWithValue(CookieJar()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SongLibraryPage(),
        ),
      ),
    );
    await pumpFrames(tester);
  }

  Future<void> openFilters(WidgetTester tester) async {
    await tester.tap(find.byIcon(LucideIcons.filter));
    await pumpFrames(tester);
  }

  Future<void> tapChip(WidgetTester tester, String label) async {
    final finder = find.widgetWithText(FilterChip, label);
    await tester.ensureVisible(finder);
    await pumpFrames(tester);
    await tester.tap(finder);
    await pumpFrames(tester);
  }

  FilterChip chip(WidgetTester tester, String label) =>
      tester.widget<FilterChip>(find.widgetWithText(FilterChip, label));

  group('filter sheet visual feedback (regression: taps not reflected)', () {
    testWidgets('tag chip shows pressed state and filters live', (
      tester,
    ) async {
      await seedSong(id: 'a', title: 'Song A', tags: const ['worship']);
      await seedSong(id: 'b', title: 'Song B');
      await pumpLibrary(tester);

      expect(find.text('Song A'), findsOneWidget);
      expect(find.text('Song B'), findsOneWidget);

      await openFilters(tester);
      await tapChip(tester, 'worship');

      // The chip must reflect its selection without reopening the sheet.
      expect(chip(tester, 'worship').selected, isTrue);
      // The list behind updates live.
      expect(find.text('Song A'), findsOneWidget);
      expect(find.text('Song B'), findsNothing);

      // Tapping again deselects and restores the list.
      await tapChip(tester, 'worship');
      expect(chip(tester, 'worship').selected, isFalse);
      expect(find.text('Song B'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await pumpFrames(tester);
      await disposeApp(tester);
    });

    testWidgets('sort choice chip shows pressed state', (tester) async {
      await seedSong(id: 'a', title: 'Alpha', songNumber: 2);
      await seedSong(id: 'b', title: 'Beta', songNumber: 1);
      await pumpLibrary(tester);

      // Default sort is title ascending: Alpha before Beta.
      expect(
        tester.getTopLeft(find.text('Alpha')).dy,
        lessThan(tester.getTopLeft(find.text('Beta')).dy),
      );

      await openFilters(tester);
      await tester.ensureVisible(
        find.widgetWithText(ChoiceChip, 'Song number'),
      );
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Song number'));
      await pumpFrames(tester);

      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Song number'),
      );
      expect(chip.selected, isTrue);
      // List re-sorted live: Beta (1) before Alpha (2).
      expect(
        tester.getTopLeft(find.text('Beta')).dy,
        lessThan(tester.getTopLeft(find.text('Alpha')).dy),
      );
      await disposeApp(tester);
    });
  });

  group('multi-select tags', () {
    testWidgets('match-all filters to songs containing every tag', (
      tester,
    ) async {
      await seedSong(id: 'a', title: 'Song A', tags: const ['worship', 'fast']);
      await seedSong(id: 'b', title: 'Song B', tags: const ['worship']);
      await seedSong(id: 'c', title: 'Song C', tags: const ['fast']);
      await seedSong(id: 'd', title: 'Song D');
      await pumpLibrary(tester);

      await openFilters(tester);
      await tapChip(tester, 'worship');
      await tapChip(tester, 'fast');

      expect(chip(tester, 'worship').selected, isTrue);
      expect(chip(tester, 'fast').selected, isTrue);
      expect(find.text('Song A'), findsOneWidget);
      expect(find.text('Song B'), findsNothing);
      expect(find.text('Song C'), findsNothing);
      expect(find.text('Song D'), findsNothing);

      // Switching to "match any" widens the result set.
      await tester.tap(find.text('Match any'));
      await pumpFrames(tester);
      expect(find.text('Song B'), findsOneWidget);
      expect(find.text('Song C'), findsOneWidget);
      expect(find.text('Song D'), findsNothing);
      await disposeApp(tester);
    });
  });

  group('content-derived filters', () {
    testWidgets('key chips come from parsed metadata and filter live', (
      tester,
    ) async {
      await seedSong(
        id: 'a',
        title: 'Song A',
        content: '{key: C}\n[C]Oh [G]say',
      );
      await seedSong(id: 'b', title: 'Song B', content: '{key: G}\n[G]Hi');
      await seedSong(id: 'c', title: 'Song C', content: 'Plain lyrics');
      await pumpLibrary(tester);

      await openFilters(tester);
      await tapChip(tester, 'C');
      expect(chip(tester, 'C').selected, isTrue);
      expect(find.text('Song A'), findsOneWidget);
      expect(find.text('Song B'), findsNothing);
      expect(find.text('Song C'), findsNothing);

      // Second key is additive (OR within keys).
      await tapChip(tester, 'G');
      expect(chip(tester, 'G').selected, isTrue);
      expect(find.text('Song B'), findsOneWidget);
      expect(find.text('Song C'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('search matches lyric text without requiring chords', (
      tester,
    ) async {
      await seedSong(
        id: 'a',
        title: 'Song A',
        content: '{key: C}\n{comment: rehearsal}\n[C]Morning [G]has come',
      );
      await seedSong(id: 'b', title: 'Song B', content: 'Plain lyrics');
      await pumpLibrary(tester);

      await tester.tap(find.byIcon(LucideIcons.search));
      await pumpFrames(tester);
      await tester.enterText(find.byType(TextField), 'morning come');
      await pumpFrames(tester);

      expect(find.text('Song A'), findsOneWidget);
      expect(find.text('Song B'), findsNothing);

      await tester.enterText(find.byType(TextField), 'rehearsal');
      await pumpFrames(tester);
      expect(find.text('Song A'), findsNothing);
      await disposeApp(tester);
    });
  });

  group('folder filter', () {
    testWidgets('multi-select folders', (tester) async {
      await seedFolder(id: 'f1', name: 'Worship');
      await seedFolder(id: 'f2', name: 'Hymns');
      await seedSong(id: 'a', title: 'Song A', folderId: 'f1');
      await seedSong(id: 'b', title: 'Song B', folderId: 'f2');
      await seedSong(id: 'c', title: 'Song C');
      await db
          .into(db.collections)
          .insert(
            CollectionsCompanion.insert(
              id: 'collection-1',
              name: 'Set list',
              songIds: const Value(['a', 'b', 'c']),
              createdAt: '2024-01-01T00:00:00Z',
              updatedAt: '2024-01-01T00:00:00Z',
            ),
          );
      await pumpLibrary(tester);

      final element = tester.element(find.byType(SongLibraryPage));
      ProviderScope.containerOf(element)
          .read(libraryControllerProvider.notifier)
          .selectCollection('collection-1');
      await pumpFrames(tester);

      await openFilters(tester);
      await tapChip(tester, 'Worship');
      expect(chip(tester, 'Worship').selected, isTrue);
      expect(find.text('Song A'), findsOneWidget);
      expect(find.text('Song B'), findsNothing);
      expect(find.text('Song C'), findsNothing);

      await tapChip(tester, 'Hymns');
      expect(chip(tester, 'Hymns').selected, isTrue);
      expect(find.text('Song B'), findsOneWidget);
      expect(find.text('Song C'), findsNothing);
      await disposeApp(tester);
    });
  });

  group('active filter chips row', () {
    testWidgets('removable chips summarize active filters and reset works', (
      tester,
    ) async {
      await seedSong(id: 'a', title: 'Song A', tags: const ['worship']);
      await seedSong(id: 'b', title: 'Song B');
      await pumpLibrary(tester);

      expect(find.byIcon(LucideIcons.filterX), findsNothing);

      await openFilters(tester);
      await tapChip(tester, 'worship');
      await tester.tap(find.text('Done'));
      await pumpFrames(tester);

      // Badge on the filter button reflects one active filter.
      expect(find.text('1'), findsOneWidget);

      // Active chip row shows the selected tag and the reset action.
      final tagChip = find.widgetWithText(InputChip, 'worship');
      expect(tagChip, findsOneWidget);
      expect(find.text('Reset filters'), findsOneWidget);

      // Deleting the tag chip restores the list.
      await tester.tap(
        find.descendant(of: tagChip, matching: find.byIcon(Icons.clear)),
      );
      await pumpFrames(tester);
      expect(find.text('Song B'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'worship'), findsNothing);
      expect(find.text('1'), findsNothing);
      await disposeApp(tester);
    });
  });
}
