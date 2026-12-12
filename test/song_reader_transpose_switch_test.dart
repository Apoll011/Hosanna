import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/app/providers.dart';
import 'package:hosanna/features/services/data/service_annotation_repository.dart';
import 'package:hosanna/features/songs/domain/chordpro/parser.dart';
import 'package:hosanna/features/songs/presentation/chordpro/song_display_settings.dart';
import 'package:hosanna/features/songs/presentation/song_reader.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

typedef _Song = ({String id, String content});

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets(
    'switching service songs never renders the previous song transpose',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          serviceAnnotationRepositoryProvider.overrideWithValue(
            _FakeServiceAnnotationRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final song = ValueNotifier<_Song?>(null);
      addTearDown(song.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder<_Song?>(
                valueListenable: song,
                builder: (context, value, _) => value == null
                    ? const SizedBox.shrink()
                    : SongReader(
                        key: ValueKey(value.id),
                        content: value.content,
                        serviceId: 'service-1',
                        songId: value.id,
                      ),
              ),
            ),
          ),
        ),
      );

      song.value = (
        id: 'song-a',
        content: '{key: C}\n{keyshift: +3}\n[Em]First song',
      );
      await tester.pumpAndSettle();
      expect(container.read(songDisplaySettingsProvider).transpose, 3);
      expect(find.text('Gm'), findsOneWidget);

      song.value = (id: 'song-b', content: '{key: C}\n[Em]Second song');
      await tester.pump();

      // The frame just built for song B still reflects that build, so a stale
      // transpose from song A would still be in the tree here.
      expect(container.read(songDisplaySettingsProvider).transpose, 0);
      expect(find.text('Em'), findsOneWidget);
      expect(find.text('Gm'), findsNothing);

      await tester.pumpAndSettle();
      expect(container.read(songDisplaySettingsProvider).transpose, 0);
      expect(find.text('Em'), findsOneWidget);
    },
  );

  group('service song transposition scope', () {
    Future<SongDisplaySettingsController> controllerFor(
      Map<String, Object> initialPrefs,
    ) async {
      SharedPreferences.setMockInitialValues(initialPrefs);
      final controller = SongDisplaySettingsController(
        await SharedPreferences.getInstance(),
      );
      addTearDown(controller.dispose);
      return controller;
    }

    SongDisplaySettings snapshot(SongDisplaySettingsController controller) =>
        controller.state;

    test('entering a service song seeds its own directive defaults', () async {
      final controller = await controllerFor({});
      controller.enterServiceSong(
        serviceId: 'service-1',
        songId: 'song-a',
        document: parseChordProDocument('{key: C}\n{keyshift: +3}\n[Em]First'),
      );
      expect(controller.state.transpose, 3);

      controller.enterServiceSong(
        serviceId: 'service-1',
        songId: 'song-b',
        document: parseChordProDocument('{key: C}\n[Em]Second'),
      );
      expect(controller.state.transpose, 0);
    });

    test(
      'displayForSong resolves the new song before its scope is entered',
      () async {
        final controller = await controllerFor({});
        controller.enterServiceSong(
          serviceId: 'service-1',
          songId: 'song-a',
          document: parseChordProDocument(
            '{key: C}\n{keyshift: +3}\n[Em]First',
          ),
        );

        final next = parseChordProDocument(
          '{key: C}\n{keyshift: +2}\n[Em]Second',
        );
        final display = controller.displayForSong(
          serviceId: 'service-1',
          songId: 'song-b',
          document: next,
          current: (
            transpose: snapshot(controller).transpose,
            capo: snapshot(controller).capo,
            variantId: snapshot(controller).variantId,
          ),
        );
        expect(display.transpose, 2);
        expect(display.capo, 0);
        expect(display.variantId, 'default');
      },
    );

    test(
      'displayForSong prefers the stored transposition for that song',
      () async {
        final controller = await controllerFor({
          'songDisplay.serviceTranspositions':
              '{"service-1|song-b":{"t":-2,"c":1}}',
        });

        final display = controller.displayForSong(
          serviceId: 'service-1',
          songId: 'song-b',
          document: parseChordProDocument(
            '{key: C}\n{keyshift: +2}\n[Em]Second',
          ),
          current: (transpose: 3, capo: 0, variantId: 'default'),
        );
        expect(display.transpose, -2);
        expect(display.capo, 1);

        controller.enterServiceSong(
          serviceId: 'service-1',
          songId: 'song-b',
          document: parseChordProDocument(
            '{key: C}\n{keyshift: +2}\n[Em]Second',
          ),
        );
        expect(controller.state.transpose, -2);
        expect(controller.state.capo, 1);
      },
    );

    test('displayForSong resolves the planned variant defaults', () async {
      final controller = await controllerFor({});
      final document = parseChordProDocument(
        '{key: C}\n{keyshift: +2}\n'
        '{start_of_version: Own}\n{keyshift: -3}\n{end_of_version}',
      );

      final display = controller.displayForSong(
        serviceId: 'service-1',
        songId: 'song-a',
        document: document,
        current: (transpose: 0, capo: 0, variantId: 'default'),
        defaultVariantId: 'own',
      );
      expect(display.transpose, -3);
      expect(display.variantId, 'own');
    });

    test('a disposed reader cannot clear the next song scope', () async {
      final controller = await controllerFor({});
      controller.enterServiceSong(
        serviceId: 'service-1',
        songId: 'song-a',
        document: parseChordProDocument('{key: C}\n{keyshift: +3}\n[Em]'),
      );
      controller.enterServiceSong(
        serviceId: 'service-1',
        songId: 'song-b',
        document: parseChordProDocument('{key: C}\n{keyshift: +2}\n[Em]'),
      );

      controller.leaveTranspositionScope(
        serviceId: 'service-1',
        songId: 'song-a',
      );
      expect(controller.state.transpose, 2);

      controller.leaveTranspositionScope(
        serviceId: 'service-1',
        songId: 'song-b',
      );
      expect(controller.state.transpose, 0);
    });
  });
}
