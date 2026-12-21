import 'dart:convert';

import 'package:drift/drift.dart';

/// A single ordered element inside a service (song or other item).
///
/// Mirrors `ServiceElement` from `@hosanna/shared`. Stored as JSON inside the
/// `services` table's `elements` column.
class ServiceElement {
  const ServiceElement({
    required this.id,
    required this.type,
    required this.title,
    this.content,
    this.position,
    this.songId,
    this.variantId,
    this.notes,
    this.passage,
    this.duration,
  });

  final String id;
  final String type;
  final String title;
  final String? content;
  final int? position;
  final String? songId;
  final String? variantId;
  final String? notes;
  final String? passage;
  final int? duration;

  factory ServiceElement.fromJson(Map<String, dynamic> json) {
    return ServiceElement(
      id: (json['id'] ?? '') as String,
      type: (json['type'] ?? 'custom') as String,
      title: (json['title'] ?? '') as String,
      content: json['content'] as String?,
      position: (json['position'] as num?)?.toInt(),
      songId: json['songId'] as String?,
      variantId: json['variantId'] as String?,
      notes: json['notes'] as String?,
      passage: json['passage'] as String?,
      duration: (json['duration'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    if (content != null) 'content': content,
    if (position != null) 'position': position,
    if (songId != null) 'songId': songId,
    if (variantId != null) 'variantId': variantId,
    if (notes != null) 'notes': notes,
    if (passage != null) 'passage': passage,
    if (duration != null) 'duration': duration,
  };
}

/// Converts `List<String>` (song tags) to/from a JSON-encoded text column.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    if (fromDb.isEmpty) return const [];
    final decoded = jsonDecode(fromDb);
    if (decoded is! List) return const [];
    return decoded.whereType<String>().toList();
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Converts `List<ServiceElement>` to/from a JSON-encoded text column.
class ServiceElementListConverter
    extends TypeConverter<List<ServiceElement>, String> {
  const ServiceElementListConverter();

  @override
  List<ServiceElement> fromSql(String fromDb) {
    if (fromDb.isEmpty) return const [];
    final decoded = jsonDecode(fromDb);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((e) => ServiceElement.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  String toSql(List<ServiceElement> value) =>
      jsonEncode(value.map((e) => e.toJson()).toList());
}

/// Columns shared by every replicated table.
///
/// `isDeleted` is the soft-delete (trash) flag; `dirty` marks rows that were
/// changed locally and still need to be pushed. `purgeAt` is when the row may
/// be hard-removed (server cron + local purge). Wire `_deleted` is a
/// hard-delete tombstone and must stay false while the row is only trashed.
///
/// `serverUpdatedAt` is the last `updatedAt` this client has acknowledged from
/// the server (pull or successful push). It is the RxDB conflict token sent as
/// `assumedMasterState.updatedAt`. Null means "never seen on server" (insert).
mixin SyncMetadata on Table {
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  BoolColumn get dirty => boolean().withDefault(const Constant(false))();
  TextColumn get purgeAt => text().nullable()();
  TextColumn get serverUpdatedAt => text().nullable()();
}

@TableIndex(name: 'songs_folder_idx', columns: {#folderId})
@TableIndex(name: 'songs_updated_idx', columns: {#updatedAt})
@DataClassName('SongRow')
class Songs extends Table with SyncMetadata {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get artist => text()();
  TextColumn get content => text()();
  TextColumn get folderId => text().nullable()();
  TextColumn get path => text()();
  TextColumn get tags => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
  IntColumn get songNumber => integer().nullable().named('song_number')();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get conflictDocument => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {path},
  ];
}

@TableIndex(name: 'folders_parent_idx', columns: {#parentId})
@DataClassName('FolderRow')
class Folders extends Table with SyncMetadata {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant('default'))();
  TextColumn get icon => text().withDefault(const Constant('default'))();
  TextColumn get parentId => text().nullable()();

  /// Derived locally from the songs/folders tables (never sent or received).
  IntColumn get songCount => integer().withDefault(const Constant(0))();

  /// Derived locally from the child folders (never sent or received).
  IntColumn get folderCount => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A user-curated grouping of songs (set list, theme, service prep, …).
///
/// Mirrors `CollectionDocType` from `@hosanna/shared`. `songIds` is stored as a
/// JSON-encoded text column, reusing [StringListConverter] like song tags.
@DataClassName('CollectionRow')
class Collections extends Table with SyncMetadata {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get color => text().withDefault(const Constant('default'))();
  TextColumn get icon => text().withDefault(const Constant('default'))();
  TextColumn get image => text().nullable()();
  TextColumn get songIds => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  /// Derived locally from [songIds] (never sent or received).
  IntColumn get songCount => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'services_date_idx', columns: {#date})
@DataClassName('ServiceRow')
class Services extends Table with SyncMetadata {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get date => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get elements => text()
      .map(const ServiceElementListConverter())
      .withDefault(const Constant('[]'))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  BoolColumn get draft => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Converts arbitrary JSON (Map/List) to/from a text column.
class JsonConverter extends TypeConverter<Object?, String> {
  const JsonConverter();

  @override
  Object? fromSql(String fromDb) {
    if (fromDb.isEmpty) return null;
    return jsonDecode(fromDb);
  }

  @override
  String toSql(Object? value) => jsonEncode(value);
}

/// Org agenda / calendar events (Studio replication collection `agendaEvents`).
@TableIndex(name: 'agenda_date_idx', columns: {#date})
@DataClassName('AgendaEventRow')
class AgendaEvents extends Table with SyncMetadata {
  TextColumn get id => text()();
  TextColumn get date => text()();
  TextColumn get title => text()();
  TextColumn get type => text()();
  TextColumn get time => text()();
  IntColumn get durationMinutes => integer().withDefault(const Constant(0))();
  TextColumn get location => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get reminder =>
      text().map(const JsonConverter()).withDefault(const Constant('{}'))();
  TextColumn get linkedServiceId => text().nullable()();
  TextColumn get responsibilities =>
      text().map(const JsonConverter()).withDefault(const Constant('[]'))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'responsibility_definitions_order_idx', columns: {#sortOrder})
@DataClassName('ResponsibilityDefinitionRow')
class ResponsibilityDefinitions extends Table {
  TextColumn get id => text()();
  TextColumn get label => text()();
  TextColumn get icon => text()();
  TextColumn get color => text()();
  TextColumn get description => text().nullable()();
  TextColumn get instructions => text().nullable()();
  IntColumn get sortOrder => integer().named('sort_order')();
  TextColumn get teamIds => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
  TextColumn get memberIds => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
  TextColumn get strategy => text().withDefault(const Constant('manual'))();
  TextColumn get strategyConfig =>
      text().map(const JsonConverter()).withDefault(const Constant('{}'))();
  TextColumn get archivedAt => text().nullable().named('archived_at')();
  TextColumn get createdAt => text().named('created_at')();
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}
