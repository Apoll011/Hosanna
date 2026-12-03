/// Presentation-level enharmonic spelling for chord symbols.
///
/// Transposition keeps its own sharp/flat math. This library only respells
/// roots that are valid but rare on a chord chart (B#, E#, Cb, Fb and double
/// accidentals) to the conventional name for the same pitch, so the renderer
/// never changes what the chord sounds like.
library;

final RegExp _rootPattern = RegExp(r'^([A-Ga-g](?:##|bb|#|b)?)(.*)$');
final RegExp _bassPattern = RegExp(r'^(.*)/([A-Ga-g](?:##|bb|#|b)?)$');

const Map<String, String> _conventionalSpellings = {
  'B#': 'C',
  'E#': 'F',
  'Cb': 'B',
  'Fb': 'E',
  'C##': 'D',
  'D##': 'E',
  'E##': 'F#',
  'F##': 'G',
  'G##': 'A',
  'A##': 'B',
  'B##': 'C#',
  'Cbb': 'Bb',
  'Dbb': 'C',
  'Ebb': 'D',
  'Fbb': 'Eb',
  'Gbb': 'F',
  'Abb': 'G',
  'Bbb': 'A',
};

String _respellNote(String note) {
  final accidental = note.substring(1);
  return _conventionalSpellings['${note[0].toUpperCase()}$accidental'] ?? note;
}

/// Respells a chord symbol's root and slash bass when they use an uncommon
/// enharmonic spelling, leaving quality and extensions untouched.
String normalizeChordSpelling(String chord) {
  final rootMatch = _rootPattern.firstMatch(chord);
  if (rootMatch == null) return chord;

  final root = _respellNote(rootMatch.group(1)!);
  final remainder = rootMatch.group(2)!;
  final bassMatch = _bassPattern.firstMatch(remainder);
  if (bassMatch == null) return '$root$remainder';

  return '$root${bassMatch.group(1)!}/${_respellNote(bassMatch.group(2)!)}';
}
