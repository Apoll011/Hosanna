import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/features/songs/domain/chordpro/chord_theory.dart';
import 'package:hosanna/features/songs/domain/chordpro/enharmonic.dart';
import 'package:hosanna/features/songs/domain/chordpro/parser.dart';
import 'package:hosanna/features/songs/presentation/chordpro/chord_pro_renderer.dart';
import 'package:hosanna/features/songs/presentation/chordpro/widgets/render_model.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';

void main() {
  group('normalizeChordSpelling', () {
    test('respells B# as C', () {
      expect(normalizeChordSpelling('B#'), 'C');
      expect(normalizeChordSpelling('B#m7'), 'Cm7');
      expect(normalizeChordSpelling('B#sus4/G#'), 'Csus4/G#');
    });

    test('respells other rare single accidentals', () {
      expect(normalizeChordSpelling('E#'), 'F');
      expect(normalizeChordSpelling('Cb'), 'B');
      expect(normalizeChordSpelling('Fb'), 'E');
    });

    test('respells double accidentals to a natural or single accidental', () {
      expect(normalizeChordSpelling('C##'), 'D');
      expect(normalizeChordSpelling('B##'), 'C#');
      expect(normalizeChordSpelling('E##7'), 'F#7');
      expect(normalizeChordSpelling('Dbb'), 'C');
      expect(normalizeChordSpelling('Fbbmaj7'), 'Ebmaj7');
      expect(normalizeChordSpelling('Abb'), 'G');
      expect(normalizeChordSpelling('Bbb7'), 'A7');
    });

    test('keeps the sounding pitch of every respelled root', () {
      const pairs = {'B#': 'C', 'E#': 'F', 'Cb': 'B', 'Fb': 'E'};
      pairs.forEach((source, normalized) {
        expect(
          resolveRootSemitone(normalized),
          resolveRootSemitone(source),
          reason: '$source should keep the pitch of $normalized',
        );
      });
    });

    test('respelled double accidentals stay readable', () {
      for (final chord in ['C##', 'D##', 'E##', 'F##', 'G##', 'A##', 'B##']) {
        expect(normalizeChordSpelling(chord), matches(RegExp(r'^[A-G]#?$')));
      }
      for (final chord in ['Cbb', 'Dbb', 'Ebb', 'Fbb', 'Gbb', 'Abb', 'Bbb']) {
        expect(normalizeChordSpelling(chord), matches(RegExp(r'^[A-G]b?$')));
      }
    });

    test('preserves quality, extensions and slash bass', () {
      expect(normalizeChordSpelling('Cbmaj7'), 'Bmaj7');
      expect(normalizeChordSpelling('Fb7b9'), 'E7b9');
      expect(normalizeChordSpelling('B#6/9'), 'C6/9');
      expect(normalizeChordSpelling('C/B#'), 'C/C');
      expect(normalizeChordSpelling('B#m7/B#'), 'Cm7/C');
      expect(normalizeChordSpelling('Fb/Dbb'), 'E/C');
      expect(normalizeChordSpelling('Bb/D'), 'Bb/D');
    });

    test('leaves conventional chords and non-chords unchanged', () {
      for (final chord in [
        'C',
        'C#',
        'Db',
        'F#m7',
        'Bbmaj7',
        'A/C#',
        'Cadd9',
        'G7sus4',
        'C6/9',
        'C5',
        'N.C.',
        '',
      ]) {
        expect(normalizeChordSpelling(chord), chord);
      }
    });
  });

  group('prepareSong normalization', () {
    PreparedSong prepare(String content, int transpose) =>
        prepareSong(parseChordPro(content).sections, transpose);

    test('renders conventional spellings for lyrics chords', () {
      final song = prepare('''
{start_of_verse}
[B#m7]Graça [E#]sem fim
{end_of_verse}
''', 0);

      final tokens = song.sections.single.lines.single.tokens;
      expect(
        tokens.map((token) => token.chord).where((chord) => chord.isNotEmpty),
        ['Cm7', 'F'],
      );
      expect(song.uniqueChords, ['Cm7', 'F']);
    });

    test('renders conventional spellings in grid sections', () {
      final song = prepare('''
{start_of_grid}
| [C/B#] [Fb] |
{end_of_grid}
''', 0);

      expect(song.sections.single.lines.single.measures.single.chords, [
        'C/C',
        'E',
      ]);
      expect(song.uniqueChords, ['C/C', 'E']);
    });

    test('keeps representative transpositions unchanged', () {
      final song = prepare('''
{start_of_verse}
[C]Um [Am]dois [F]três [G]quatro
{end_of_verse}
''', 2);

      expect(song.uniqueChords, ['D', 'Bm', 'G', 'A']);
    });

    test('keeps representative downward transpositions unchanged', () {
      final song = prepare('''
{start_of_verse}
[C]Um [Am]dois [F]três [G]quatro
{end_of_verse}
''', -1);

      expect(song.uniqueChords, ['B', 'G#m', 'E', 'F#']);
    });

    test('does not mutate the parsed ChordPro source', () {
      const content = '{start_of_verse}\n[B#]Graça\n{end_of_verse}\n';
      prepare(content, 0);

      final chord = parseChordPro(content)
          .sections
          .single
          .lines
          .single
          .segments!
          .single
          .chord;
      expect(chord, 'B#');
    });
  });

  testWidgets('ChordProRenderer shows the normalized chord label', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ChordProRenderer(
            document: parseChordProDocument(
              '{key: B}\n{start_of_verse}\n[B#m7]Graça\n{end_of_verse}\n',
            ),
            showChords: true,
          ),
        ),
      ),
    );

    expect(find.text('Cm7'), findsOneWidget);
    expect(find.text('B#m7'), findsNothing);
  });
}
