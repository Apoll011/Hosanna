import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/features/songs/domain/chordpro/parser.dart';
import 'package:hosanna/features/songs/presentation/chordpro/chord_pro_renderer.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Widget _host(String content, {String chordNotationId = 'international'}) =>
    MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ChordProRenderer(
          document: parseChordProDocument(content),
          showChords: true,
          chordNotationId: chordNotationId,
        ),
      ),
    );

void main() {
  test('suite tags accumulate and comment styles parse', () {
    final ast = parseChordPro('''
{tags: adoração, lenta}
{tags: ao vivo}
{comment_box: Atenção|warning}
''');
    expect(ast.metadata['tags'], 'ao vivo,adoração,lenta');
    final line = ast.sections.single.lines.single;
    expect(line.type, 'comment_box');
    expect(line.text, 'Atenção');
    expect(line.style, 'warning');
  });

  testWidgets('renders converted slash chords without changing parsed chords', (
    tester,
  ) async {
    const source = '''
{start_of_verse}
[Cmaj7/E]test
{end_of_verse}
''';
    await tester.pumpWidget(_host(source, chordNotationId: 'latin'));

    expect(find.text('Domaj7/Mi'), findsOneWidget);
    final chord = parseChordPro(source)
        .sections
        .single
        .lines
        .single
        .segments!
        .single
        .chord;
    expect(chord, 'Cmaj7/E');
  });

  test('grid barlines split measures and yt aliases youtube', () {
    final ast = parseChordPro('''
{yt: https://youtu.be/dQw4w9WgXcQ}
{start_of_grid}
| [G] [D] | [Em] [C] |
{end_of_grid}
''');
    expect(ast.metadata['youtube'], 'https://youtu.be/dQw4w9WgXcQ');
    final line = ast.sections.single.lines.single;
    expect(line.startBarline, '|');
    expect(line.measures!.length, 2);
    expect(line.measures![0].chords.map((c) => c.chord), ['G', 'D']);
    expect(line.measures![1].endBarline, '|');
  });

  group('ChordPro parser key_note support', () {
    test('parses key_note directive in header', () {
      const input = '''
{title: Canção da Graça}
{key: C}
{key_note: Verso 4 e final modulam para D (meio tom acima)}

{start_of_verse}
[C]Graça bendita e sublime
{end_of_verse}
''';

      final ast = parseChordPro(input);

      expect(
        ast.metadata['keyNote'],
        'Verso 4 e final modulam para D (meio tom acima)',
      );
      expect(
        ast.metadata['key_note'],
        'Verso 4 e final modulam para D (meio tom acima)',
      );
      expect(ast.metadata['key'], 'C');
      expect(ast.sections.length, 1);
      expect(ast.sections.first.type, 'verse');
    });

    test('supports aliases: key note, keynote, kn, key_notes', () {
      final variations = [
        '{key note: Modula para D}',
        '{keynote: Modula para D}',
        '{kn: Modula para D}',
        '{key_notes: Modula para D}',
      ];

      for (final directive in variations) {
        final input =
            '''
{title: Teste}
{key: C}
$directive

{start_of_verse}
[C]Graça
{end_of_verse}
''';
        final ast = parseChordPro(input);
        expect(
          ast.metadata['keyNote'],
          'Modula para D',
          reason: 'Failed for $directive',
        );
        expect(
          ast.metadata['key_note'],
          'Modula para D',
          reason: 'Failed for $directive',
        );
      }
    });

    test('parses inline key_note inside a section', () {
      const input = '''
{title: Teste}
{key: C}

{start_of_verse}
[C]Graça
{key_note: Verso 4 e final modulam para D (meio tom acima)}
[D]Glória
{end_of_verse}
''';

      final ast = parseChordPro(input);
      expect(ast.sections.length, 1);
      final verse = ast.sections.first;
      expect(verse.lines.length, 3);
      expect(verse.lines[1].type, 'key_note');
      expect(
        verse.lines[1].text,
        'Verso 4 e final modulam para D (meio tom acima)',
      );
    });

    test('parses key_note between sections', () {
      const input = '''
{title: Teste}
{key: C}

{start_of_verse}
[C]Verso 1
{end_of_verse}

{key_note: Modula para D}

{start_of_verse}
[D]Verso 2
{end_of_verse}
''';

      final ast = parseChordPro(input);
      expect(ast.sections.length, 3);
      expect(ast.sections[0].type, 'verse');
      expect(ast.sections[1].type, 'comment');
      expect(ast.sections[1].lines.first.type, 'key_note');
      expect(ast.sections[1].lines.first.text, 'Modula para D');
      expect(ast.sections[2].type, 'verse');
    });

    test('variant inherits and can override key_note', () {
      const input = '''
{title: Teste}
{key: C}
{key_note: Padrão modula para D}

{start_of_verse}
[C]Letra
{end_of_verse}

{start_of_version: Acústico}
{key_note: Acústico permanece em C}
{start_of_verse}
[C]Letra acústica
{end_of_verse}
{end_of_version}

{start_of_version: Ao Vivo}
{start_of_verse}
[C]Letra ao vivo
{end_of_verse}
{end_of_version}
''';

      final doc = parseChordProDocument(input);
      expect(doc.defaultVersion.metadata['keyNote'], 'Padrão modula para D');

      final acustico = selectVersion(doc, slugifyVariantName('Acústico'));
      expect(acustico.metadata['keyNote'], 'Acústico permanece em C');

      final aoVivo = selectVersion(doc, slugifyVariantName('Ao Vivo'));
      // Inherits from previous version
      expect(aoVivo.metadata['keyNote'], 'Acústico permanece em C');
    });
  });

  group('part sections', () {
    test('parses start_of_part with a title and sop/eop aliases', () {
      final ast = parseChordPro('''
{title: Teste}
{start_of_part: Refrão final}
[C]Última vez
{end_of_part}
''');
      final part = ast.sections.single;
      expect(part.type, 'part');
      expect(part.label, 'Refrão final');
      expect(part.lines.single.type, 'lyrics');

      final alias = parseChordPro('{sop: Intro}\n[G]riff\n{eop}');
      expect(alias.sections.single.type, 'part');
      expect(alias.sections.single.label, 'Intro');
    });

    test('end_of_version closes an open part inside a version', () {
      const input = '''
{title: Teste}
{start_of_verse}
[G]principal
{end_of_verse}

{start_of_version: Acústico}
{start_of_part: Intro}
[G]riff
{end_of_version}
''';
      final doc = parseChordProDocument(input);
      expect(doc.errors, isEmpty);
      final variant = selectVersion(doc, slugifyVariantName('Acústico'));
      expect(variant.body.single.type, 'part');
      expect(variant.body.single.label, 'Intro');
      expect(doc.defaultVersion.body.single.type, 'verse');
    });

    testWidgets('renders the part title, defaulting to Parte', (tester) async {
      await tester.pumpWidget(
        _host('''
{title: Teste}
{start_of_part: Refrão final}
[G]Canta
{end_of_part}
'''),
      );
      await tester.pumpAndSettle();
      expect(find.text('Refrão final'), findsOneWidget);

      await tester.pumpWidget(
        _host('''
{title: Teste}
{start_of_part}
[G]Canta
{end_of_part}
'''),
      );
      await tester.pumpAndSettle();
      expect(find.text('Parte'), findsOneWidget);
    });
  });

  group('transpose alias', () {
    test('maps transpose to key_shift', () {
      final ast = parseChordPro('{title: Teste}\n{transpose: 2}\n[G]x\n');
      expect(ast.metadata['keyShift'], '2');
      expect(ast.metadata.containsKey('transpose'), isFalse);

      final doc = parseChordProDocument('''
{title: Teste}
{start_of_version: Acústico}
{transpose: -1}
[G]x
{end_of_version}
''');
      final variant = selectVersion(doc, slugifyVariantName('Acústico'));
      expect(variant.declaredDirectives.contains('key_shift'), isTrue);
      expect(variant.metadata['keyShift'], '-1');
    });
  });

  group('tab blocks', () {
    test('keeps every directive except end_of_tab as tab text', () {
      final ast = parseChordPro('''
{start_of_tab: Solo}
e|--0--|
{c: keep me}
{end_of_tab}
''');
      final tab = ast.sections.single;
      expect(tab.type, 'tab');
      expect(tab.label, 'Solo');
      expect(tab.lines.map((l) => l.text), ['e|--0--|', '{c: keep me}']);
    });
  });

  group('ChordProRenderer key_note widget display', () {
    testWidgets('renders key_note in metadata header', (tester) async {
      const content = '''
{title: Canção de Louvor}
{key: C}
{key_note: Verso 4 e final modulam para D (meio tom acima)}

{start_of_verse}
[C]Graça sem fim
{end_of_verse}
''';

      await tester.pumpWidget(_host(content));
      await tester.pumpAndSettle();

      expect(
        find.text('Verso 4 e final modulam para D (meio tom acima)'),
        findsOneWidget,
      );
      expect(find.byIcon(LucideIcons.music), findsOneWidget);
      expect(find.text('Tom: C'), findsOneWidget);
    });

    testWidgets('renders key_note inline inside a section', (tester) async {
      const content = '''
{title: Canção}
{key: C}

{start_of_verse}
[C]Graça sem fim
{key_note: Subir meio tom para Eb}
[Eb]Nova vida
{end_of_verse}
''';

      await tester.pumpWidget(_host(content));
      await tester.pumpAndSettle();

      expect(find.text('Subir meio tom para Eb'), findsWidgets);
      expect(find.byIcon(LucideIcons.music), findsWidgets);
    });
  });
}
