import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/db/tables.dart';

void main() {
  test('service element preserves the selected song variant in JSON', () {
    final element = ServiceElement.fromJson({
      'id': 'song-1',
      'type': 'song',
      'title': 'Song',
      'songId': 'library-song-1',
      'variantId': 'acoustic',
    });

    expect(element.variantId, 'acoustic');
    expect(element.toJson()['variantId'], 'acoustic');
  });

  test('service element without a variant keeps the default behavior', () {
    final element = ServiceElement.fromJson({
      'id': 'song-1',
      'type': 'song',
      'title': 'Song',
      'songId': 'library-song-1',
    });

    expect(element.variantId, isNull);
    expect(element.toJson().containsKey('variantId'), isFalse);
  });
}
