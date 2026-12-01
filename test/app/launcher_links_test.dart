import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/app/launcher_links.dart';

void main() {
  group('launcherLinkLocation', () {
    test('maps stage tools to their routes', () {
      expect(
        launcherLinkLocation(Uri.parse('hosanna://metronome')),
        '/metronome',
      );
      expect(launcherLinkLocation(Uri.parse('hosanna://tuner')), '/tuner');
      expect(
        launcherLinkLocation(Uri.parse('hosanna://circle-of-fifths')),
        '/circle-of-fifths',
      );
    });

    test('opens a song by id from a launcher widget', () {
      expect(
        launcherLinkLocation(Uri.parse('hosanna://songs/song-123')),
        '/songs/song-123',
      );
    });
  });
}
