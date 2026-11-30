import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/db/database.dart';
import 'package:hosanna/features/songs/presentation/song_filters.dart';

SongRow _song({
  required String id,
  required String title,
  String content = '',
  String? folderId,
  List<String> tags = const [],
  int? songNumber,
}) {
  return SongRow(
    isDeleted: false,
    dirty: false,
    id: id,
    title: title,
    artist: 'Artist',
    content: content,
    folderId: folderId,
    path: '',
    tags: tags,
    songNumber: songNumber,
    createdAt: '2025-01-01T00:00:00Z',
    updatedAt: '2025-01-01T00:00:00Z',
  );
}

void main() {
  final worshipSong = _song(
    id: 'worship',
    title: 'Praise',
    content: '{key: C}\n[C]Sing [G]praise',
    folderId: 'worship-folder',
    tags: const ['worship', 'fast'],
    songNumber: 1,
  );
  final hymn = _song(
    id: 'hymn',
    title: 'Amazing Grace',
    content: '{key: G}\nAmazing grace',
    folderId: 'hymn-folder',
    tags: const ['hymn'],
  );

  test('extracts metadata and only exposes present keys', () {
    final metadata = extractSongMetaById([worshipSong, hymn]);

    expect(metadata['worship']?.key, 'C');
    expect(metadata['worship']?.hasChords, isTrue);
    expect(metadata['hymn']?.key, 'G');
    expect(metadata['hymn']?.hasChords, isFalse);
    expect(keyOptionsFrom(metadata), ['C', 'G']);
    expect(tagOptionsFrom([worshipSong, hymn]), ['fast', 'hymn', 'worship']);
  });

  test('filters folders, keys, tags, and searches lyrics by default', () {
    final settings = const FilterSettings(
      selectedFolders: {'worship-folder'},
      selectedKeys: {'C'},
      selectedTags: {'worship', 'fast'},
    );
    final result = applySongFilters(
      [worshipSong, hymn],
      settings: settings,
      query: 'sing',
      metaBySongId: extractSongMetaById([worshipSong, hymn]),
    );

    expect(result.map((song) => song.id), ['worship']);
    expect(
      applySongFilters(
        [worshipSong, hymn],
        settings: settings,
        query: 'lyrics-not-present',
        metaBySongId: extractSongMetaById([worshipSong, hymn]),
      ),
      isEmpty,
    );
  });

  test('searches lyric text without ChordPro directives or chord symbols', () {
    final song = _song(
      id: 'directive-search',
      title: 'Sunday Song',
      content: '''
{title: Hallelujah}
{key: C}
{comment: A hidden rehearsal note}
[C]Sing [G]the [Am]morning
{start_of_chorus}
[F]Hope [C]is [G]here
{end_of_chorus}
{start_of_version: Acoustic}
[Dm]Quiet [C]evening
{end_of_version}
''',
    );

    expect(applySongFilters([song], query: 'sing morning'), hasLength(1));
    expect(applySongFilters([song], query: 'quiet evening'), hasLength(1));
    expect(applySongFilters([song], query: 'rehearsal'), isEmpty);
    expect(applySongFilters([song], query: 'Hallelujah'), isEmpty);
  });

  test('tag matching supports all and any modes', () {
    const allTags = FilterSettings(
      selectedTags: {'worship', 'hymn'},
      tagMatchAll: true,
    );
    const anyTag = FilterSettings(
      selectedTags: {'worship', 'hymn'},
      tagMatchAll: false,
    );

    expect(applySongFilters([worshipSong, hymn], settings: allTags), isEmpty);
    expect(
      applySongFilters([
        worshipSong,
        hymn,
      ], settings: anyTag).map((song) => song.id),
      {'worship', 'hymn'},
    );
  });

  test('sorts songs and filters numbered songs', () {
    final result = applySongFilters(
      [hymn, worshipSong],
      settings: const FilterSettings(
        sort: SongSort.songNumber,
        songNumberFilter: SongNumberFilter.numbered,
      ),
    );

    expect(result.map((song) => song.id), ['worship']);
  });
}
