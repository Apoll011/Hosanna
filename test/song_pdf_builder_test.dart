import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/features/export/domain/song_pdf_builder.dart';
import 'package:hosanna/features/songs/domain/chordpro/parser.dart';

const _sample = '''
{title: Amazing Grace}
{artist: Banda Hosanna}
{key: G}
{tempo: 72}

{start_of_verse}
[G]Amazing grace, how [C]sweet the sound
[G]That saved a [D]wretch like me
{end_of_verse}

{start_of_chorus}
[D]How sweet the sound
{end_of_chorus}

{start_of_grid: Instrumental}
| G | C | D | G |
{end_of_grid}

{start_of_version: Versão de Estúdio}
{start_of_verse}
[Am]Another [F]take
{end_of_verse}
{end_of_version}
''';

/// Concatenates the text drawn by the PDF, so tests can assert which
/// arrangement actually made it into the document.
String _pdfText(Uint8List bytes) {
  final streamMarker = ascii.encode('stream');
  final endMarker = ascii.encode('endstream');
  final text = StringBuffer();

  for (var i = 0; i < bytes.length - streamMarker.length; i++) {
    var isStream = true;
    for (var j = 0; j < streamMarker.length; j++) {
      if (bytes[i + j] != streamMarker[j]) {
        isStream = false;
        break;
      }
    }
    if (!isStream) continue;

    var start = i + streamMarker.length;
    if (start < bytes.length && bytes[start] == 13) start++;
    if (start < bytes.length && bytes[start] == 10) start++;

    var end = start;
    while (end <= bytes.length - endMarker.length) {
      var isEnd = true;
      for (var j = 0; j < endMarker.length; j++) {
        if (bytes[end + j] != endMarker[j]) {
          isEnd = false;
          break;
        }
      }
      if (isEnd) break;
      end++;
    }
    if (end > bytes.length) break;

    try {
      final content = latin1.decode(
        ZLibCodec().decode(Uint8List.sublistView(bytes, start, end)),
      );
      for (final match in RegExp(r'\[\((.*?)\)\]TJ').allMatches(content)) {
        text.write('${match.group(1)} ');
      }
    } catch (_) {
      // Not a compressed page stream.
    }
    i = end;
  }
  return text.toString();
}

void main() {
  group('buildSongPdf', () {
    test('builds a valid single-column PDF', () async {
      final bytes = await buildSongPdf(
        content: _sample,
        fallbackTitle: 'Amazing Grace',
      );
      expect(bytes.length, greaterThan(0));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('builds a two-column PDF with diagrams', () async {
      final bytes = await buildSongPdf(
        content: _sample,
        fallbackTitle: 'Amazing Grace',
        options: const SongPdfOptions(
          showDiagrams: true,
          twoColumn: true,
          transpose: 2,
          capo: 2,
          sectionColorBackground: true,
        ),
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('renders only the selected variant', () async {
      final variantBytes = await buildSongPdf(
        content: _sample,
        options: SongPdfOptions(
          variantId: slugifyVariantName('Versão de Estúdio'),
          instrument: 'piano',
          showDiagrams: true,
        ),
      );
      final variantText = _pdfText(variantBytes);
      expect(variantText, contains('Another'));
      expect(variantText, isNot(contains('sweet the sound')));

      final defaultBytes = await buildSongPdf(content: _sample);
      final defaultText = _pdfText(defaultBytes);
      expect(defaultText, contains('sweet the sound'));
      expect(defaultText, isNot(contains('Another')));
    });

    test('builds a long two-column PDF without overflowing', () async {
      final content = StringBuffer('{title: Canção Longa}\n{key: C}\n');
      for (var verse = 1; verse <= 8; verse++) {
        content.writeln('{start_of_verse: Verso $verse}');
        for (var line = 0; line < 6; line++) {
          content.writeln(
            '[C]Linha $line da estrofe $verse, com [G]algumas palavras',
          );
        }
        content.writeln('{end_of_verse}');
      }

      final bytes = await buildSongPdf(
        content: content.toString(),
        options: const SongPdfOptions(twoColumn: true, showDiagrams: true),
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('builds without chords', () async {
      final bytes = await buildSongPdf(
        content: _sample,
        options: const SongPdfOptions(showChords: false),
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('builds with key_note directive', () async {
      const content = '''
{title: Amazing Grace}
{key: C}
{key_note: Verso 4 e final modulam para D (meio tom acima)}

{start_of_verse}
[C]Graça sem fim
{key_note: Modulação}
[D]Glória
{end_of_verse}
''';
      final bytes = await buildSongPdf(content: content);
      expect(bytes.length, greaterThan(0));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
