import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/db/database.dart';
import 'package:hosanna/core/sync/adapters.dart';
import 'package:hosanna/features/services/data/service_repository.dart';

void main() {
  test('v2 collections table without song_count is migrated', () async {
    final dir = Directory.systemTemp.createTempSync('hosanna_migration');
    final file = File('${dir.path}/hosanna.db');
    addTearDown(() => dir.deleteSync(recursive: true));

    // Simulate a database created while `collections.songCount` did not exist
    // yet: `collections` loses the column again and the file is tagged as v2,
    // exactly like a device that upgraded from the previous build.
    final current = AppDatabase(NativeDatabase(file));
    await current.customStatement(
      'ALTER TABLE collections DROP COLUMN song_count',
    );
    await current.customStatement('PRAGMA user_version = 2');
    await current.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(() => db.close());

    // Pulling a collection writes the row and then reads it back, which is what
    // used to throw `Null check operator used on a null value`.
    final adapter = CollectionReplicationAdapter(db);
    await adapter.upsertFromWire([
      {
        'id': 'c1',
        'name': 'Sunday Set',
        'songIds': ['s1'],
        'createdAt': '2024-01-01T00:00:00Z',
        'updatedAt': '2024-01-02T00:00:00Z',
      },
    ]);
    await adapter.refreshLocalCounts();

    final rows = await db.select(db.collections).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Sunday Set');
    expect(rows.single.songIds, ['s1']);
  });

  test('v7 services table without draft is migrated', () async {
    final dir = Directory.systemTemp.createTempSync('hosanna_migration');
    final file = File('${dir.path}/hosanna.db');
    addTearDown(() => dir.deleteSync(recursive: true));

    final current = AppDatabase(NativeDatabase(file));
    await current.into(current.services).insert(
      ServicesCompanion.insert(
        id: 'svc-existing',
        name: 'Existing Service',
        date: '2026-12-01',
        createdAt: '2026-12-01T00:00:00.000Z',
        updatedAt: '2026-12-01T00:00:00.000Z',
      ),
    );
    await current.customStatement('ALTER TABLE services DROP COLUMN draft');
    await current.customStatement('PRAGMA user_version = 7');
    await current.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(() => db.close());

    final existing = await db.select(db.services).getSingle();
    expect(existing.draft, isFalse);

    final adapter = ServiceReplicationAdapter(db);
    await adapter.upsertFromWire([
      {
        'id': 'svc-draft',
        'name': 'Draft Service',
        'date': '2026-12-08',
        'notes': '',
        'elements': <Map<String, dynamic>>[],
        'archived': false,
        'draft': true,
        'createdAt': '2026-12-02T00:00:00.000Z',
        'updatedAt': '2026-12-02T00:00:00.000Z',
        'isDeleted': false,
        'purgeAt': null,
        '_deleted': false,
      },
    ]);

    final draft = await (db.select(
      db.services,
    )..where((t) => t.id.equals('svc-draft'))).getSingle();
    expect(draft.draft, isTrue);
  });

  test('service list hides unpublished drafts', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() => db.close());

    final adapter = ServiceReplicationAdapter(db);
    Map<String, dynamic> wire(String id, {required bool draft}) => {
      'id': id,
      'name': id,
      'date': '2026-12-01',
      'notes': '',
      'elements': <Map<String, dynamic>>[],
      'archived': false,
      'draft': draft,
      'createdAt': '2026-12-01T00:00:00.000Z',
      'updatedAt': '2026-12-01T00:00:00.000Z',
      'isDeleted': false,
      'purgeAt': null,
      '_deleted': false,
    };
    await adapter.upsertFromWire([
      wire('published', draft: false),
      wire('draft', draft: true),
    ]);

    final services = await ServiceRepository(db).watchServices().first;
    expect(services.map((s) => s.id), ['published']);
  });

  test(
    'responsibility definitions are pulled locally and never pushed',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() => db.close());
      final adapter = ResponsibilityDefinitionReplicationAdapter(db);

      await adapter.upsertFromWire([
        {
          'id': 'definition-1',
          'label': 'Sound',
          'icon': 'volume',
          'color': 'sky',
          'description': null,
          'instructions': 'Check the microphones',
          'sortOrder': 0,
          'teamIds': ['team-1'],
          'memberIds': ['member-1'],
          'strategy': 'rotate',
          'strategyConfig': {'count': 1},
          'archivedAt': null,
          'createdAt': '2026-12-01T00:00:00.000Z',
          'updatedAt': '2026-12-02T00:00:00.000Z',
        },
      ]);

      final rows = await db.select(db.responsibilityDefinitions).get();
      expect(rows, hasLength(1));
      expect(rows.single.teamIds, ['team-1']);
      expect(rows.single.strategyConfig, {'count': 1});
      expect(await adapter.collectChanges(), isEmpty);
    },
  );
}
