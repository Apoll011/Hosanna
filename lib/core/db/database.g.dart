// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SongsTable extends Songs with TableInfo<$SongsTable, SongRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<String> purgeAt = GeneratedColumn<String>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($SongsTable.$convertertags);
  static const VerificationMeta _songNumberMeta = const VerificationMeta(
    'songNumber',
  );
  @override
  late final GeneratedColumn<int> songNumber = GeneratedColumn<int>(
    'song_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conflictDocumentMeta = const VerificationMeta(
    'conflictDocument',
  );
  @override
  late final GeneratedColumn<String> conflictDocument = GeneratedColumn<String>(
    'conflict_document',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    title,
    artist,
    content,
    folderId,
    path,
    tags,
    songNumber,
    createdAt,
    updatedAt,
    conflictDocument,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('song_number')) {
      context.handle(
        _songNumberMeta,
        songNumber.isAcceptableOrUnknown(data['song_number']!, _songNumberMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('conflict_document')) {
      context.handle(
        _conflictDocumentMeta,
        conflictDocument.isAcceptableOrUnknown(
          data['conflict_document']!,
          _conflictDocumentMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {path},
  ];
  @override
  SongRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongRow(
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purge_at'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      tags: $SongsTable.$convertertags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        )!,
      ),
      songNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}song_number'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      conflictDocument: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_document'],
      ),
    );
  }

  @override
  $SongsTable createAlias(String alias) {
    return $SongsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertertags =
      const StringListConverter();
}

class SongRow extends DataClass implements Insertable<SongRow> {
  final bool isDeleted;
  final bool dirty;
  final String? purgeAt;
  final String? serverUpdatedAt;
  final String id;
  final String title;
  final String artist;
  final String content;
  final String? folderId;
  final String path;
  final List<String> tags;
  final int? songNumber;
  final String createdAt;
  final String updatedAt;
  final String? conflictDocument;
  const SongRow({
    required this.isDeleted,
    required this.dirty,
    this.purgeAt,
    this.serverUpdatedAt,
    required this.id,
    required this.title,
    required this.artist,
    required this.content,
    this.folderId,
    required this.path,
    required this.tags,
    this.songNumber,
    required this.createdAt,
    required this.updatedAt,
    this.conflictDocument,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<String>(purgeAt);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt);
    }
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    map['path'] = Variable<String>(path);
    {
      map['tags'] = Variable<String>($SongsTable.$convertertags.toSql(tags));
    }
    if (!nullToAbsent || songNumber != null) {
      map['song_number'] = Variable<int>(songNumber);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || conflictDocument != null) {
      map['conflict_document'] = Variable<String>(conflictDocument);
    }
    return map;
  }

  SongsCompanion toCompanion(bool nullToAbsent) {
    return SongsCompanion(
      isDeleted: Value(isDeleted),
      dirty: Value(dirty),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      id: Value(id),
      title: Value(title),
      artist: Value(artist),
      content: Value(content),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      path: Value(path),
      tags: Value(tags),
      songNumber: songNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(songNumber),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      conflictDocument: conflictDocument == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictDocument),
    );
  }

  factory SongRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongRow(
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      purgeAt: serializer.fromJson<String?>(json['purgeAt']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      content: serializer.fromJson<String>(json['content']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      path: serializer.fromJson<String>(json['path']),
      tags: serializer.fromJson<List<String>>(json['tags']),
      songNumber: serializer.fromJson<int?>(json['songNumber']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      conflictDocument: serializer.fromJson<String?>(json['conflictDocument']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'dirty': serializer.toJson<bool>(dirty),
      'purgeAt': serializer.toJson<String?>(purgeAt),
      'serverUpdatedAt': serializer.toJson<String?>(serverUpdatedAt),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'content': serializer.toJson<String>(content),
      'folderId': serializer.toJson<String?>(folderId),
      'path': serializer.toJson<String>(path),
      'tags': serializer.toJson<List<String>>(tags),
      'songNumber': serializer.toJson<int?>(songNumber),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'conflictDocument': serializer.toJson<String?>(conflictDocument),
    };
  }

  SongRow copyWith({
    bool? isDeleted,
    bool? dirty,
    Value<String?> purgeAt = const Value.absent(),
    Value<String?> serverUpdatedAt = const Value.absent(),
    String? id,
    String? title,
    String? artist,
    String? content,
    Value<String?> folderId = const Value.absent(),
    String? path,
    List<String>? tags,
    Value<int?> songNumber = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    Value<String?> conflictDocument = const Value.absent(),
  }) => SongRow(
    isDeleted: isDeleted ?? this.isDeleted,
    dirty: dirty ?? this.dirty,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    id: id ?? this.id,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    content: content ?? this.content,
    folderId: folderId.present ? folderId.value : this.folderId,
    path: path ?? this.path,
    tags: tags ?? this.tags,
    songNumber: songNumber.present ? songNumber.value : this.songNumber,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    conflictDocument: conflictDocument.present
        ? conflictDocument.value
        : this.conflictDocument,
  );
  SongRow copyWithCompanion(SongsCompanion data) {
    return SongRow(
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      content: data.content.present ? data.content.value : this.content,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      path: data.path.present ? data.path.value : this.path,
      tags: data.tags.present ? data.tags.value : this.tags,
      songNumber: data.songNumber.present
          ? data.songNumber.value
          : this.songNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      conflictDocument: data.conflictDocument.present
          ? data.conflictDocument.value
          : this.conflictDocument,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongRow(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('content: $content, ')
          ..write('folderId: $folderId, ')
          ..write('path: $path, ')
          ..write('tags: $tags, ')
          ..write('songNumber: $songNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('conflictDocument: $conflictDocument')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    title,
    artist,
    content,
    folderId,
    path,
    tags,
    songNumber,
    createdAt,
    updatedAt,
    conflictDocument,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongRow &&
          other.isDeleted == this.isDeleted &&
          other.dirty == this.dirty &&
          other.purgeAt == this.purgeAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.id == this.id &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.content == this.content &&
          other.folderId == this.folderId &&
          other.path == this.path &&
          other.tags == this.tags &&
          other.songNumber == this.songNumber &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.conflictDocument == this.conflictDocument);
}

class SongsCompanion extends UpdateCompanion<SongRow> {
  final Value<bool> isDeleted;
  final Value<bool> dirty;
  final Value<String?> purgeAt;
  final Value<String?> serverUpdatedAt;
  final Value<String> id;
  final Value<String> title;
  final Value<String> artist;
  final Value<String> content;
  final Value<String?> folderId;
  final Value<String> path;
  final Value<List<String>> tags;
  final Value<int?> songNumber;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> conflictDocument;
  final Value<int> rowid;
  const SongsCompanion({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.content = const Value.absent(),
    this.folderId = const Value.absent(),
    this.path = const Value.absent(),
    this.tags = const Value.absent(),
    this.songNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.conflictDocument = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongsCompanion.insert({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required String id,
    required String title,
    required String artist,
    required String content,
    this.folderId = const Value.absent(),
    required String path,
    this.tags = const Value.absent(),
    this.songNumber = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.conflictDocument = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       artist = Value(artist),
       content = Value(content),
       path = Value(path),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SongRow> custom({
    Expression<bool>? isDeleted,
    Expression<bool>? dirty,
    Expression<String>? purgeAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? content,
    Expression<String>? folderId,
    Expression<String>? path,
    Expression<String>? tags,
    Expression<int>? songNumber,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? conflictDocument,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (dirty != null) 'dirty': dirty,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (content != null) 'content': content,
      if (folderId != null) 'folder_id': folderId,
      if (path != null) 'path': path,
      if (tags != null) 'tags': tags,
      if (songNumber != null) 'song_number': songNumber,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (conflictDocument != null) 'conflict_document': conflictDocument,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongsCompanion copyWith({
    Value<bool>? isDeleted,
    Value<bool>? dirty,
    Value<String?>? purgeAt,
    Value<String?>? serverUpdatedAt,
    Value<String>? id,
    Value<String>? title,
    Value<String>? artist,
    Value<String>? content,
    Value<String?>? folderId,
    Value<String>? path,
    Value<List<String>>? tags,
    Value<int?>? songNumber,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? conflictDocument,
    Value<int>? rowid,
  }) {
    return SongsCompanion(
      isDeleted: isDeleted ?? this.isDeleted,
      dirty: dirty ?? this.dirty,
      purgeAt: purgeAt ?? this.purgeAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      content: content ?? this.content,
      folderId: folderId ?? this.folderId,
      path: path ?? this.path,
      tags: tags ?? this.tags,
      songNumber: songNumber ?? this.songNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      conflictDocument: conflictDocument ?? this.conflictDocument,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<String>(purgeAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $SongsTable.$convertertags.toSql(tags.value),
      );
    }
    if (songNumber.present) {
      map['song_number'] = Variable<int>(songNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (conflictDocument.present) {
      map['conflict_document'] = Variable<String>(conflictDocument.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongsCompanion(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('content: $content, ')
          ..write('folderId: $folderId, ')
          ..write('path: $path, ')
          ..write('tags: $tags, ')
          ..write('songNumber: $songNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('conflictDocument: $conflictDocument, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoldersTable extends Folders with TableInfo<$FoldersTable, FolderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<String> purgeAt = GeneratedColumn<String>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _songCountMeta = const VerificationMeta(
    'songCount',
  );
  @override
  late final GeneratedColumn<int> songCount = GeneratedColumn<int>(
    'song_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _folderCountMeta = const VerificationMeta(
    'folderCount',
  );
  @override
  late final GeneratedColumn<int> folderCount = GeneratedColumn<int>(
    'folder_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    name,
    color,
    icon,
    parentId,
    songCount,
    folderCount,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<FolderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('song_count')) {
      context.handle(
        _songCountMeta,
        songCount.isAcceptableOrUnknown(data['song_count']!, _songCountMeta),
      );
    }
    if (data.containsKey('folder_count')) {
      context.handle(
        _folderCountMeta,
        folderCount.isAcceptableOrUnknown(
          data['folder_count']!,
          _folderCountMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FolderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FolderRow(
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purge_at'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      songCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}song_count'],
      )!,
      folderCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FoldersTable createAlias(String alias) {
    return $FoldersTable(attachedDatabase, alias);
  }
}

class FolderRow extends DataClass implements Insertable<FolderRow> {
  final bool isDeleted;
  final bool dirty;
  final String? purgeAt;
  final String? serverUpdatedAt;
  final String id;
  final String name;
  final String color;
  final String icon;
  final String? parentId;

  /// Derived locally from the songs/folders tables (never sent or received).
  final int songCount;

  /// Derived locally from the child folders (never sent or received).
  final int folderCount;
  final String createdAt;
  final String updatedAt;
  const FolderRow({
    required this.isDeleted,
    required this.dirty,
    this.purgeAt,
    this.serverUpdatedAt,
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    this.parentId,
    required this.songCount,
    required this.folderCount,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<String>(purgeAt);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<String>(color);
    map['icon'] = Variable<String>(icon);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['song_count'] = Variable<int>(songCount);
    map['folder_count'] = Variable<int>(folderCount);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  FoldersCompanion toCompanion(bool nullToAbsent) {
    return FoldersCompanion(
      isDeleted: Value(isDeleted),
      dirty: Value(dirty),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      id: Value(id),
      name: Value(name),
      color: Value(color),
      icon: Value(icon),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      songCount: Value(songCount),
      folderCount: Value(folderCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FolderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FolderRow(
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      purgeAt: serializer.fromJson<String?>(json['purgeAt']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String>(json['color']),
      icon: serializer.fromJson<String>(json['icon']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      songCount: serializer.fromJson<int>(json['songCount']),
      folderCount: serializer.fromJson<int>(json['folderCount']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'dirty': serializer.toJson<bool>(dirty),
      'purgeAt': serializer.toJson<String?>(purgeAt),
      'serverUpdatedAt': serializer.toJson<String?>(serverUpdatedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String>(color),
      'icon': serializer.toJson<String>(icon),
      'parentId': serializer.toJson<String?>(parentId),
      'songCount': serializer.toJson<int>(songCount),
      'folderCount': serializer.toJson<int>(folderCount),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  FolderRow copyWith({
    bool? isDeleted,
    bool? dirty,
    Value<String?> purgeAt = const Value.absent(),
    Value<String?> serverUpdatedAt = const Value.absent(),
    String? id,
    String? name,
    String? color,
    String? icon,
    Value<String?> parentId = const Value.absent(),
    int? songCount,
    int? folderCount,
    String? createdAt,
    String? updatedAt,
  }) => FolderRow(
    isDeleted: isDeleted ?? this.isDeleted,
    dirty: dirty ?? this.dirty,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    color: color ?? this.color,
    icon: icon ?? this.icon,
    parentId: parentId.present ? parentId.value : this.parentId,
    songCount: songCount ?? this.songCount,
    folderCount: folderCount ?? this.folderCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FolderRow copyWithCompanion(FoldersCompanion data) {
    return FolderRow(
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      icon: data.icon.present ? data.icon.value : this.icon,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      songCount: data.songCount.present ? data.songCount.value : this.songCount,
      folderCount: data.folderCount.present
          ? data.folderCount.value
          : this.folderCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FolderRow(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('parentId: $parentId, ')
          ..write('songCount: $songCount, ')
          ..write('folderCount: $folderCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    name,
    color,
    icon,
    parentId,
    songCount,
    folderCount,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FolderRow &&
          other.isDeleted == this.isDeleted &&
          other.dirty == this.dirty &&
          other.purgeAt == this.purgeAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.icon == this.icon &&
          other.parentId == this.parentId &&
          other.songCount == this.songCount &&
          other.folderCount == this.folderCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FoldersCompanion extends UpdateCompanion<FolderRow> {
  final Value<bool> isDeleted;
  final Value<bool> dirty;
  final Value<String?> purgeAt;
  final Value<String?> serverUpdatedAt;
  final Value<String> id;
  final Value<String> name;
  final Value<String> color;
  final Value<String> icon;
  final Value<String?> parentId;
  final Value<int> songCount;
  final Value<int> folderCount;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const FoldersCompanion({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.parentId = const Value.absent(),
    this.songCount = const Value.absent(),
    this.folderCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoldersCompanion.insert({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required String id,
    required String name,
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.parentId = const Value.absent(),
    this.songCount = const Value.absent(),
    this.folderCount = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<FolderRow> custom({
    Expression<bool>? isDeleted,
    Expression<bool>? dirty,
    Expression<String>? purgeAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? color,
    Expression<String>? icon,
    Expression<String>? parentId,
    Expression<int>? songCount,
    Expression<int>? folderCount,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (dirty != null) 'dirty': dirty,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (icon != null) 'icon': icon,
      if (parentId != null) 'parent_id': parentId,
      if (songCount != null) 'song_count': songCount,
      if (folderCount != null) 'folder_count': folderCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoldersCompanion copyWith({
    Value<bool>? isDeleted,
    Value<bool>? dirty,
    Value<String?>? purgeAt,
    Value<String?>? serverUpdatedAt,
    Value<String>? id,
    Value<String>? name,
    Value<String>? color,
    Value<String>? icon,
    Value<String?>? parentId,
    Value<int>? songCount,
    Value<int>? folderCount,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return FoldersCompanion(
      isDeleted: isDeleted ?? this.isDeleted,
      dirty: dirty ?? this.dirty,
      purgeAt: purgeAt ?? this.purgeAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      parentId: parentId ?? this.parentId,
      songCount: songCount ?? this.songCount,
      folderCount: folderCount ?? this.folderCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<String>(purgeAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (songCount.present) {
      map['song_count'] = Variable<int>(songCount.value);
    }
    if (folderCount.present) {
      map['folder_count'] = Variable<int>(folderCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoldersCompanion(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('parentId: $parentId, ')
          ..write('songCount: $songCount, ')
          ..write('folderCount: $folderCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServicesTable extends Services
    with TableInfo<$ServicesTable, ServiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<String> purgeAt = GeneratedColumn<String>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<ServiceElement>, String>
  elements = GeneratedColumn<String>(
    'elements',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<ServiceElement>>($ServicesTable.$converterelements);
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _draftMeta = const VerificationMeta('draft');
  @override
  late final GeneratedColumn<bool> draft = GeneratedColumn<bool>(
    'draft',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("draft" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    name,
    date,
    notes,
    elements,
    archived,
    draft,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'services';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('draft')) {
      context.handle(
        _draftMeta,
        draft.isAcceptableOrUnknown(data['draft']!, _draftMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceRow(
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purge_at'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      elements: $ServicesTable.$converterelements.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}elements'],
        )!,
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      draft: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}draft'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ServicesTable createAlias(String alias) {
    return $ServicesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<ServiceElement>, String> $converterelements =
      const ServiceElementListConverter();
}

class ServiceRow extends DataClass implements Insertable<ServiceRow> {
  final bool isDeleted;
  final bool dirty;
  final String? purgeAt;
  final String? serverUpdatedAt;
  final String id;
  final String name;
  final String date;
  final String? notes;
  final List<ServiceElement> elements;
  final bool archived;
  final bool draft;
  final String createdAt;
  final String updatedAt;
  const ServiceRow({
    required this.isDeleted,
    required this.dirty,
    this.purgeAt,
    this.serverUpdatedAt,
    required this.id,
    required this.name,
    required this.date,
    this.notes,
    required this.elements,
    required this.archived,
    required this.draft,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<String>(purgeAt);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['elements'] = Variable<String>(
        $ServicesTable.$converterelements.toSql(elements),
      );
    }
    map['archived'] = Variable<bool>(archived);
    map['draft'] = Variable<bool>(draft);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  ServicesCompanion toCompanion(bool nullToAbsent) {
    return ServicesCompanion(
      isDeleted: Value(isDeleted),
      dirty: Value(dirty),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      id: Value(id),
      name: Value(name),
      date: Value(date),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      elements: Value(elements),
      archived: Value(archived),
      draft: Value(draft),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ServiceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceRow(
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      purgeAt: serializer.fromJson<String?>(json['purgeAt']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      date: serializer.fromJson<String>(json['date']),
      notes: serializer.fromJson<String?>(json['notes']),
      elements: serializer.fromJson<List<ServiceElement>>(json['elements']),
      archived: serializer.fromJson<bool>(json['archived']),
      draft: serializer.fromJson<bool>(json['draft']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'dirty': serializer.toJson<bool>(dirty),
      'purgeAt': serializer.toJson<String?>(purgeAt),
      'serverUpdatedAt': serializer.toJson<String?>(serverUpdatedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'date': serializer.toJson<String>(date),
      'notes': serializer.toJson<String?>(notes),
      'elements': serializer.toJson<List<ServiceElement>>(elements),
      'archived': serializer.toJson<bool>(archived),
      'draft': serializer.toJson<bool>(draft),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  ServiceRow copyWith({
    bool? isDeleted,
    bool? dirty,
    Value<String?> purgeAt = const Value.absent(),
    Value<String?> serverUpdatedAt = const Value.absent(),
    String? id,
    String? name,
    String? date,
    Value<String?> notes = const Value.absent(),
    List<ServiceElement>? elements,
    bool? archived,
    bool? draft,
    String? createdAt,
    String? updatedAt,
  }) => ServiceRow(
    isDeleted: isDeleted ?? this.isDeleted,
    dirty: dirty ?? this.dirty,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    date: date ?? this.date,
    notes: notes.present ? notes.value : this.notes,
    elements: elements ?? this.elements,
    archived: archived ?? this.archived,
    draft: draft ?? this.draft,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ServiceRow copyWithCompanion(ServicesCompanion data) {
    return ServiceRow(
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      date: data.date.present ? data.date.value : this.date,
      notes: data.notes.present ? data.notes.value : this.notes,
      elements: data.elements.present ? data.elements.value : this.elements,
      archived: data.archived.present ? data.archived.value : this.archived,
      draft: data.draft.present ? data.draft.value : this.draft,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceRow(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('date: $date, ')
          ..write('notes: $notes, ')
          ..write('elements: $elements, ')
          ..write('archived: $archived, ')
          ..write('draft: $draft, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    name,
    date,
    notes,
    elements,
    archived,
    draft,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceRow &&
          other.isDeleted == this.isDeleted &&
          other.dirty == this.dirty &&
          other.purgeAt == this.purgeAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.date == this.date &&
          other.notes == this.notes &&
          other.elements == this.elements &&
          other.archived == this.archived &&
          other.draft == this.draft &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ServicesCompanion extends UpdateCompanion<ServiceRow> {
  final Value<bool> isDeleted;
  final Value<bool> dirty;
  final Value<String?> purgeAt;
  final Value<String?> serverUpdatedAt;
  final Value<String> id;
  final Value<String> name;
  final Value<String> date;
  final Value<String?> notes;
  final Value<List<ServiceElement>> elements;
  final Value<bool> archived;
  final Value<bool> draft;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const ServicesCompanion({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.date = const Value.absent(),
    this.notes = const Value.absent(),
    this.elements = const Value.absent(),
    this.archived = const Value.absent(),
    this.draft = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServicesCompanion.insert({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required String id,
    required String name,
    required String date,
    this.notes = const Value.absent(),
    this.elements = const Value.absent(),
    this.archived = const Value.absent(),
    this.draft = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       date = Value(date),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ServiceRow> custom({
    Expression<bool>? isDeleted,
    Expression<bool>? dirty,
    Expression<String>? purgeAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? date,
    Expression<String>? notes,
    Expression<String>? elements,
    Expression<bool>? archived,
    Expression<bool>? draft,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (dirty != null) 'dirty': dirty,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (date != null) 'date': date,
      if (notes != null) 'notes': notes,
      if (elements != null) 'elements': elements,
      if (archived != null) 'archived': archived,
      if (draft != null) 'draft': draft,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServicesCompanion copyWith({
    Value<bool>? isDeleted,
    Value<bool>? dirty,
    Value<String?>? purgeAt,
    Value<String?>? serverUpdatedAt,
    Value<String>? id,
    Value<String>? name,
    Value<String>? date,
    Value<String?>? notes,
    Value<List<ServiceElement>>? elements,
    Value<bool>? archived,
    Value<bool>? draft,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return ServicesCompanion(
      isDeleted: isDeleted ?? this.isDeleted,
      dirty: dirty ?? this.dirty,
      purgeAt: purgeAt ?? this.purgeAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      elements: elements ?? this.elements,
      archived: archived ?? this.archived,
      draft: draft ?? this.draft,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<String>(purgeAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (elements.present) {
      map['elements'] = Variable<String>(
        $ServicesTable.$converterelements.toSql(elements.value),
      );
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (draft.present) {
      map['draft'] = Variable<bool>(draft.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServicesCompanion(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('date: $date, ')
          ..write('notes: $notes, ')
          ..write('elements: $elements, ')
          ..write('archived: $archived, ')
          ..write('draft: $draft, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, CollectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<String> purgeAt = GeneratedColumn<String>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> songIds =
      GeneratedColumn<String>(
        'song_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($CollectionsTable.$convertersongIds);
  static const VerificationMeta _songCountMeta = const VerificationMeta(
    'songCount',
  );
  @override
  late final GeneratedColumn<int> songCount = GeneratedColumn<int>(
    'song_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    name,
    description,
    color,
    icon,
    image,
    songIds,
    songCount,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('song_count')) {
      context.handle(
        _songCountMeta,
        songCount.isAcceptableOrUnknown(data['song_count']!, _songCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CollectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionRow(
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purge_at'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      songIds: $CollectionsTable.$convertersongIds.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}song_ids'],
        )!,
      ),
      songCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}song_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertersongIds =
      const StringListConverter();
}

class CollectionRow extends DataClass implements Insertable<CollectionRow> {
  final bool isDeleted;
  final bool dirty;
  final String? purgeAt;
  final String? serverUpdatedAt;
  final String id;
  final String name;
  final String? description;
  final String color;
  final String icon;
  final String? image;
  final List<String> songIds;

  /// Derived locally from [songIds] (never sent or received).
  final int songCount;
  final String createdAt;
  final String updatedAt;
  const CollectionRow({
    required this.isDeleted,
    required this.dirty,
    this.purgeAt,
    this.serverUpdatedAt,
    required this.id,
    required this.name,
    this.description,
    required this.color,
    required this.icon,
    this.image,
    required this.songIds,
    required this.songCount,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<String>(purgeAt);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['color'] = Variable<String>(color);
    map['icon'] = Variable<String>(icon);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    {
      map['song_ids'] = Variable<String>(
        $CollectionsTable.$convertersongIds.toSql(songIds),
      );
    }
    map['song_count'] = Variable<int>(songCount);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      isDeleted: Value(isDeleted),
      dirty: Value(dirty),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      color: Value(color),
      icon: Value(icon),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      songIds: Value(songIds),
      songCount: Value(songCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CollectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionRow(
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      purgeAt: serializer.fromJson<String?>(json['purgeAt']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      color: serializer.fromJson<String>(json['color']),
      icon: serializer.fromJson<String>(json['icon']),
      image: serializer.fromJson<String?>(json['image']),
      songIds: serializer.fromJson<List<String>>(json['songIds']),
      songCount: serializer.fromJson<int>(json['songCount']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'dirty': serializer.toJson<bool>(dirty),
      'purgeAt': serializer.toJson<String?>(purgeAt),
      'serverUpdatedAt': serializer.toJson<String?>(serverUpdatedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'color': serializer.toJson<String>(color),
      'icon': serializer.toJson<String>(icon),
      'image': serializer.toJson<String?>(image),
      'songIds': serializer.toJson<List<String>>(songIds),
      'songCount': serializer.toJson<int>(songCount),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  CollectionRow copyWith({
    bool? isDeleted,
    bool? dirty,
    Value<String?> purgeAt = const Value.absent(),
    Value<String?> serverUpdatedAt = const Value.absent(),
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    String? color,
    String? icon,
    Value<String?> image = const Value.absent(),
    List<String>? songIds,
    int? songCount,
    String? createdAt,
    String? updatedAt,
  }) => CollectionRow(
    isDeleted: isDeleted ?? this.isDeleted,
    dirty: dirty ?? this.dirty,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    color: color ?? this.color,
    icon: icon ?? this.icon,
    image: image.present ? image.value : this.image,
    songIds: songIds ?? this.songIds,
    songCount: songCount ?? this.songCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CollectionRow copyWithCompanion(CollectionsCompanion data) {
    return CollectionRow(
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      color: data.color.present ? data.color.value : this.color,
      icon: data.icon.present ? data.icon.value : this.icon,
      image: data.image.present ? data.image.value : this.image,
      songIds: data.songIds.present ? data.songIds.value : this.songIds,
      songCount: data.songCount.present ? data.songCount.value : this.songCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionRow(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('image: $image, ')
          ..write('songIds: $songIds, ')
          ..write('songCount: $songCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    name,
    description,
    color,
    icon,
    image,
    songIds,
    songCount,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionRow &&
          other.isDeleted == this.isDeleted &&
          other.dirty == this.dirty &&
          other.purgeAt == this.purgeAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.color == this.color &&
          other.icon == this.icon &&
          other.image == this.image &&
          other.songIds == this.songIds &&
          other.songCount == this.songCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CollectionsCompanion extends UpdateCompanion<CollectionRow> {
  final Value<bool> isDeleted;
  final Value<bool> dirty;
  final Value<String?> purgeAt;
  final Value<String?> serverUpdatedAt;
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String> color;
  final Value<String> icon;
  final Value<String?> image;
  final Value<List<String>> songIds;
  final Value<int> songCount;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const CollectionsCompanion({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.image = const Value.absent(),
    this.songIds = const Value.absent(),
    this.songCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.image = const Value.absent(),
    this.songIds = const Value.absent(),
    this.songCount = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CollectionRow> custom({
    Expression<bool>? isDeleted,
    Expression<bool>? dirty,
    Expression<String>? purgeAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? color,
    Expression<String>? icon,
    Expression<String>? image,
    Expression<String>? songIds,
    Expression<int>? songCount,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (dirty != null) 'dirty': dirty,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (color != null) 'color': color,
      if (icon != null) 'icon': icon,
      if (image != null) 'image': image,
      if (songIds != null) 'song_ids': songIds,
      if (songCount != null) 'song_count': songCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectionsCompanion copyWith({
    Value<bool>? isDeleted,
    Value<bool>? dirty,
    Value<String?>? purgeAt,
    Value<String?>? serverUpdatedAt,
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String>? color,
    Value<String>? icon,
    Value<String?>? image,
    Value<List<String>>? songIds,
    Value<int>? songCount,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return CollectionsCompanion(
      isDeleted: isDeleted ?? this.isDeleted,
      dirty: dirty ?? this.dirty,
      purgeAt: purgeAt ?? this.purgeAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      image: image ?? this.image,
      songIds: songIds ?? this.songIds,
      songCount: songCount ?? this.songCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<String>(purgeAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (songIds.present) {
      map['song_ids'] = Variable<String>(
        $CollectionsTable.$convertersongIds.toSql(songIds.value),
      );
    }
    if (songCount.present) {
      map['song_count'] = Variable<int>(songCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('image: $image, ')
          ..write('songIds: $songIds, ')
          ..write('songCount: $songCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AgendaEventsTable extends AgendaEvents
    with TableInfo<$AgendaEventsTable, AgendaEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgendaEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<String> purgeAt = GeneratedColumn<String>(
    'purge_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'server_updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String> reminder =
      GeneratedColumn<String>(
        'reminder',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      ).withConverter<Object?>($AgendaEventsTable.$converterreminder);
  static const VerificationMeta _linkedServiceIdMeta = const VerificationMeta(
    'linkedServiceId',
  );
  @override
  late final GeneratedColumn<String> linkedServiceId = GeneratedColumn<String>(
    'linked_service_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String>
  responsibilities = GeneratedColumn<String>(
    'responsibilities',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<Object?>($AgendaEventsTable.$converterresponsibilities);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    date,
    title,
    type,
    time,
    durationMinutes,
    location,
    notes,
    reminder,
    linkedServiceId,
    responsibilities,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agenda_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<AgendaEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    }
    if (data.containsKey('server_updated_at')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['server_updated_at']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('linked_service_id')) {
      context.handle(
        _linkedServiceIdMeta,
        linkedServiceId.isAcceptableOrUnknown(
          data['linked_service_id']!,
          _linkedServiceIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AgendaEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgendaEventRow(
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purge_at'],
      ),
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      reminder: $AgendaEventsTable.$converterreminder.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder'],
        )!,
      ),
      linkedServiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_service_id'],
      ),
      responsibilities: $AgendaEventsTable.$converterresponsibilities.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}responsibilities'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AgendaEventsTable createAlias(String alias) {
    return $AgendaEventsTable(attachedDatabase, alias);
  }

  static TypeConverter<Object?, String> $converterreminder =
      const JsonConverter();
  static TypeConverter<Object?, String> $converterresponsibilities =
      const JsonConverter();
}

class AgendaEventRow extends DataClass implements Insertable<AgendaEventRow> {
  final bool isDeleted;
  final bool dirty;
  final String? purgeAt;
  final String? serverUpdatedAt;
  final String id;
  final String date;
  final String title;
  final String type;
  final String time;
  final int durationMinutes;
  final String? location;
  final String? notes;
  final Object? reminder;
  final String? linkedServiceId;
  final Object? responsibilities;
  final String createdAt;
  final String updatedAt;
  const AgendaEventRow({
    required this.isDeleted,
    required this.dirty,
    this.purgeAt,
    this.serverUpdatedAt,
    required this.id,
    required this.date,
    required this.title,
    required this.type,
    required this.time,
    required this.durationMinutes,
    this.location,
    this.notes,
    this.reminder,
    this.linkedServiceId,
    this.responsibilities,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['dirty'] = Variable<bool>(dirty);
    if (!nullToAbsent || purgeAt != null) {
      map['purge_at'] = Variable<String>(purgeAt);
    }
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt);
    }
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['time'] = Variable<String>(time);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || reminder != null) {
      map['reminder'] = Variable<String>(
        $AgendaEventsTable.$converterreminder.toSql(reminder),
      );
    }
    if (!nullToAbsent || linkedServiceId != null) {
      map['linked_service_id'] = Variable<String>(linkedServiceId);
    }
    if (!nullToAbsent || responsibilities != null) {
      map['responsibilities'] = Variable<String>(
        $AgendaEventsTable.$converterresponsibilities.toSql(responsibilities),
      );
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  AgendaEventsCompanion toCompanion(bool nullToAbsent) {
    return AgendaEventsCompanion(
      isDeleted: Value(isDeleted),
      dirty: Value(dirty),
      purgeAt: purgeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purgeAt),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      id: Value(id),
      date: Value(date),
      title: Value(title),
      type: Value(type),
      time: Value(time),
      durationMinutes: Value(durationMinutes),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      reminder: reminder == null && nullToAbsent
          ? const Value.absent()
          : Value(reminder),
      linkedServiceId: linkedServiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedServiceId),
      responsibilities: responsibilities == null && nullToAbsent
          ? const Value.absent()
          : Value(responsibilities),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AgendaEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgendaEventRow(
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      purgeAt: serializer.fromJson<String?>(json['purgeAt']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      time: serializer.fromJson<String>(json['time']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      location: serializer.fromJson<String?>(json['location']),
      notes: serializer.fromJson<String?>(json['notes']),
      reminder: serializer.fromJson<Object?>(json['reminder']),
      linkedServiceId: serializer.fromJson<String?>(json['linkedServiceId']),
      responsibilities: serializer.fromJson<Object?>(json['responsibilities']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'dirty': serializer.toJson<bool>(dirty),
      'purgeAt': serializer.toJson<String?>(purgeAt),
      'serverUpdatedAt': serializer.toJson<String?>(serverUpdatedAt),
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'time': serializer.toJson<String>(time),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'location': serializer.toJson<String?>(location),
      'notes': serializer.toJson<String?>(notes),
      'reminder': serializer.toJson<Object?>(reminder),
      'linkedServiceId': serializer.toJson<String?>(linkedServiceId),
      'responsibilities': serializer.toJson<Object?>(responsibilities),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  AgendaEventRow copyWith({
    bool? isDeleted,
    bool? dirty,
    Value<String?> purgeAt = const Value.absent(),
    Value<String?> serverUpdatedAt = const Value.absent(),
    String? id,
    String? date,
    String? title,
    String? type,
    String? time,
    int? durationMinutes,
    Value<String?> location = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<Object?> reminder = const Value.absent(),
    Value<String?> linkedServiceId = const Value.absent(),
    Value<Object?> responsibilities = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => AgendaEventRow(
    isDeleted: isDeleted ?? this.isDeleted,
    dirty: dirty ?? this.dirty,
    purgeAt: purgeAt.present ? purgeAt.value : this.purgeAt,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    id: id ?? this.id,
    date: date ?? this.date,
    title: title ?? this.title,
    type: type ?? this.type,
    time: time ?? this.time,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    location: location.present ? location.value : this.location,
    notes: notes.present ? notes.value : this.notes,
    reminder: reminder.present ? reminder.value : this.reminder,
    linkedServiceId: linkedServiceId.present
        ? linkedServiceId.value
        : this.linkedServiceId,
    responsibilities: responsibilities.present
        ? responsibilities.value
        : this.responsibilities,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AgendaEventRow copyWithCompanion(AgendaEventsCompanion data) {
    return AgendaEventRow(
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      time: data.time.present ? data.time.value : this.time,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      location: data.location.present ? data.location.value : this.location,
      notes: data.notes.present ? data.notes.value : this.notes,
      reminder: data.reminder.present ? data.reminder.value : this.reminder,
      linkedServiceId: data.linkedServiceId.present
          ? data.linkedServiceId.value
          : this.linkedServiceId,
      responsibilities: data.responsibilities.present
          ? data.responsibilities.value
          : this.responsibilities,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgendaEventRow(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('time: $time, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('reminder: $reminder, ')
          ..write('linkedServiceId: $linkedServiceId, ')
          ..write('responsibilities: $responsibilities, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isDeleted,
    dirty,
    purgeAt,
    serverUpdatedAt,
    id,
    date,
    title,
    type,
    time,
    durationMinutes,
    location,
    notes,
    reminder,
    linkedServiceId,
    responsibilities,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgendaEventRow &&
          other.isDeleted == this.isDeleted &&
          other.dirty == this.dirty &&
          other.purgeAt == this.purgeAt &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.id == this.id &&
          other.date == this.date &&
          other.title == this.title &&
          other.type == this.type &&
          other.time == this.time &&
          other.durationMinutes == this.durationMinutes &&
          other.location == this.location &&
          other.notes == this.notes &&
          other.reminder == this.reminder &&
          other.linkedServiceId == this.linkedServiceId &&
          other.responsibilities == this.responsibilities &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AgendaEventsCompanion extends UpdateCompanion<AgendaEventRow> {
  final Value<bool> isDeleted;
  final Value<bool> dirty;
  final Value<String?> purgeAt;
  final Value<String?> serverUpdatedAt;
  final Value<String> id;
  final Value<String> date;
  final Value<String> title;
  final Value<String> type;
  final Value<String> time;
  final Value<int> durationMinutes;
  final Value<String?> location;
  final Value<String?> notes;
  final Value<Object?> reminder;
  final Value<String?> linkedServiceId;
  final Value<Object?> responsibilities;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const AgendaEventsCompanion({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.time = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminder = const Value.absent(),
    this.linkedServiceId = const Value.absent(),
    this.responsibilities = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AgendaEventsCompanion.insert({
    this.isDeleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    required String id,
    required String date,
    required String title,
    required String type,
    required String time,
    this.durationMinutes = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.reminder = const Value.absent(),
    this.linkedServiceId = const Value.absent(),
    this.responsibilities = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       title = Value(title),
       type = Value(type),
       time = Value(time),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AgendaEventRow> custom({
    Expression<bool>? isDeleted,
    Expression<bool>? dirty,
    Expression<String>? purgeAt,
    Expression<String>? serverUpdatedAt,
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? title,
    Expression<String>? type,
    Expression<String>? time,
    Expression<int>? durationMinutes,
    Expression<String>? location,
    Expression<String>? notes,
    Expression<String>? reminder,
    Expression<String>? linkedServiceId,
    Expression<String>? responsibilities,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (dirty != null) 'dirty': dirty,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (serverUpdatedAt != null) 'server_updated_at': serverUpdatedAt,
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (time != null) 'time': time,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (location != null) 'location': location,
      if (notes != null) 'notes': notes,
      if (reminder != null) 'reminder': reminder,
      if (linkedServiceId != null) 'linked_service_id': linkedServiceId,
      if (responsibilities != null) 'responsibilities': responsibilities,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AgendaEventsCompanion copyWith({
    Value<bool>? isDeleted,
    Value<bool>? dirty,
    Value<String?>? purgeAt,
    Value<String?>? serverUpdatedAt,
    Value<String>? id,
    Value<String>? date,
    Value<String>? title,
    Value<String>? type,
    Value<String>? time,
    Value<int>? durationMinutes,
    Value<String?>? location,
    Value<String?>? notes,
    Value<Object?>? reminder,
    Value<String?>? linkedServiceId,
    Value<Object?>? responsibilities,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return AgendaEventsCompanion(
      isDeleted: isDeleted ?? this.isDeleted,
      dirty: dirty ?? this.dirty,
      purgeAt: purgeAt ?? this.purgeAt,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      type: type ?? this.type,
      time: time ?? this.time,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      reminder: reminder ?? this.reminder,
      linkedServiceId: linkedServiceId ?? this.linkedServiceId,
      responsibilities: responsibilities ?? this.responsibilities,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<String>(purgeAt.value);
    }
    if (serverUpdatedAt.present) {
      map['server_updated_at'] = Variable<String>(serverUpdatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reminder.present) {
      map['reminder'] = Variable<String>(
        $AgendaEventsTable.$converterreminder.toSql(reminder.value),
      );
    }
    if (linkedServiceId.present) {
      map['linked_service_id'] = Variable<String>(linkedServiceId.value);
    }
    if (responsibilities.present) {
      map['responsibilities'] = Variable<String>(
        $AgendaEventsTable.$converterresponsibilities.toSql(
          responsibilities.value,
        ),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgendaEventsCompanion(')
          ..write('isDeleted: $isDeleted, ')
          ..write('dirty: $dirty, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('time: $time, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('reminder: $reminder, ')
          ..write('linkedServiceId: $linkedServiceId, ')
          ..write('responsibilities: $responsibilities, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResponsibilityDefinitionsTable extends ResponsibilityDefinitions
    with
        TableInfo<
          $ResponsibilityDefinitionsTable,
          ResponsibilityDefinitionRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResponsibilityDefinitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> teamIds =
      GeneratedColumn<String>(
        'team_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>(
        $ResponsibilityDefinitionsTable.$converterteamIds,
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> memberIds =
      GeneratedColumn<String>(
        'member_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>(
        $ResponsibilityDefinitionsTable.$convertermemberIds,
      );
  static const VerificationMeta _strategyMeta = const VerificationMeta(
    'strategy',
  );
  @override
  late final GeneratedColumn<String> strategy = GeneratedColumn<String>(
    'strategy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Object?, String> strategyConfig =
      GeneratedColumn<String>(
        'strategy_config',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      ).withConverter<Object?>(
        $ResponsibilityDefinitionsTable.$converterstrategyConfig,
      );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<String> archivedAt = GeneratedColumn<String>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    label,
    icon,
    color,
    description,
    instructions,
    sortOrder,
    teamIds,
    memberIds,
    strategy,
    strategyConfig,
    archivedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'responsibility_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResponsibilityDefinitionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('strategy')) {
      context.handle(
        _strategyMeta,
        strategy.isAcceptableOrUnknown(data['strategy']!, _strategyMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResponsibilityDefinitionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResponsibilityDefinitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      teamIds: $ResponsibilityDefinitionsTable.$converterteamIds.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}team_ids'],
        )!,
      ),
      memberIds: $ResponsibilityDefinitionsTable.$convertermemberIds.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}member_ids'],
        )!,
      ),
      strategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strategy'],
      )!,
      strategyConfig: $ResponsibilityDefinitionsTable.$converterstrategyConfig
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}strategy_config'],
            )!,
          ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ResponsibilityDefinitionsTable createAlias(String alias) {
    return $ResponsibilityDefinitionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterteamIds =
      const StringListConverter();
  static TypeConverter<List<String>, String> $convertermemberIds =
      const StringListConverter();
  static TypeConverter<Object?, String> $converterstrategyConfig =
      const JsonConverter();
}

class ResponsibilityDefinitionRow extends DataClass
    implements Insertable<ResponsibilityDefinitionRow> {
  final String id;
  final String label;
  final String icon;
  final String color;
  final String? description;
  final String? instructions;
  final int sortOrder;
  final List<String> teamIds;
  final List<String> memberIds;
  final String strategy;
  final Object? strategyConfig;
  final String? archivedAt;
  final String createdAt;
  final String updatedAt;
  const ResponsibilityDefinitionRow({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    this.description,
    this.instructions,
    required this.sortOrder,
    required this.teamIds,
    required this.memberIds,
    required this.strategy,
    this.strategyConfig,
    this.archivedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label'] = Variable<String>(label);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || instructions != null) {
      map['instructions'] = Variable<String>(instructions);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    {
      map['team_ids'] = Variable<String>(
        $ResponsibilityDefinitionsTable.$converterteamIds.toSql(teamIds),
      );
    }
    {
      map['member_ids'] = Variable<String>(
        $ResponsibilityDefinitionsTable.$convertermemberIds.toSql(memberIds),
      );
    }
    map['strategy'] = Variable<String>(strategy);
    if (!nullToAbsent || strategyConfig != null) {
      map['strategy_config'] = Variable<String>(
        $ResponsibilityDefinitionsTable.$converterstrategyConfig.toSql(
          strategyConfig,
        ),
      );
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<String>(archivedAt);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  ResponsibilityDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return ResponsibilityDefinitionsCompanion(
      id: Value(id),
      label: Value(label),
      icon: Value(icon),
      color: Value(color),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      instructions: instructions == null && nullToAbsent
          ? const Value.absent()
          : Value(instructions),
      sortOrder: Value(sortOrder),
      teamIds: Value(teamIds),
      memberIds: Value(memberIds),
      strategy: Value(strategy),
      strategyConfig: strategyConfig == null && nullToAbsent
          ? const Value.absent()
          : Value(strategyConfig),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ResponsibilityDefinitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResponsibilityDefinitionRow(
      id: serializer.fromJson<String>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<String>(json['color']),
      description: serializer.fromJson<String?>(json['description']),
      instructions: serializer.fromJson<String?>(json['instructions']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      teamIds: serializer.fromJson<List<String>>(json['teamIds']),
      memberIds: serializer.fromJson<List<String>>(json['memberIds']),
      strategy: serializer.fromJson<String>(json['strategy']),
      strategyConfig: serializer.fromJson<Object?>(json['strategyConfig']),
      archivedAt: serializer.fromJson<String?>(json['archivedAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'label': serializer.toJson<String>(label),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<String>(color),
      'description': serializer.toJson<String?>(description),
      'instructions': serializer.toJson<String?>(instructions),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'teamIds': serializer.toJson<List<String>>(teamIds),
      'memberIds': serializer.toJson<List<String>>(memberIds),
      'strategy': serializer.toJson<String>(strategy),
      'strategyConfig': serializer.toJson<Object?>(strategyConfig),
      'archivedAt': serializer.toJson<String?>(archivedAt),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  ResponsibilityDefinitionRow copyWith({
    String? id,
    String? label,
    String? icon,
    String? color,
    Value<String?> description = const Value.absent(),
    Value<String?> instructions = const Value.absent(),
    int? sortOrder,
    List<String>? teamIds,
    List<String>? memberIds,
    String? strategy,
    Value<Object?> strategyConfig = const Value.absent(),
    Value<String?> archivedAt = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => ResponsibilityDefinitionRow(
    id: id ?? this.id,
    label: label ?? this.label,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    description: description.present ? description.value : this.description,
    instructions: instructions.present ? instructions.value : this.instructions,
    sortOrder: sortOrder ?? this.sortOrder,
    teamIds: teamIds ?? this.teamIds,
    memberIds: memberIds ?? this.memberIds,
    strategy: strategy ?? this.strategy,
    strategyConfig: strategyConfig.present
        ? strategyConfig.value
        : this.strategyConfig,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ResponsibilityDefinitionRow copyWithCompanion(
    ResponsibilityDefinitionsCompanion data,
  ) {
    return ResponsibilityDefinitionRow(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      description: data.description.present
          ? data.description.value
          : this.description,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      teamIds: data.teamIds.present ? data.teamIds.value : this.teamIds,
      memberIds: data.memberIds.present ? data.memberIds.value : this.memberIds,
      strategy: data.strategy.present ? data.strategy.value : this.strategy,
      strategyConfig: data.strategyConfig.present
          ? data.strategyConfig.value
          : this.strategyConfig,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResponsibilityDefinitionRow(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('teamIds: $teamIds, ')
          ..write('memberIds: $memberIds, ')
          ..write('strategy: $strategy, ')
          ..write('strategyConfig: $strategyConfig, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    label,
    icon,
    color,
    description,
    instructions,
    sortOrder,
    teamIds,
    memberIds,
    strategy,
    strategyConfig,
    archivedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResponsibilityDefinitionRow &&
          other.id == this.id &&
          other.label == this.label &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.description == this.description &&
          other.instructions == this.instructions &&
          other.sortOrder == this.sortOrder &&
          other.teamIds == this.teamIds &&
          other.memberIds == this.memberIds &&
          other.strategy == this.strategy &&
          other.strategyConfig == this.strategyConfig &&
          other.archivedAt == this.archivedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ResponsibilityDefinitionsCompanion
    extends UpdateCompanion<ResponsibilityDefinitionRow> {
  final Value<String> id;
  final Value<String> label;
  final Value<String> icon;
  final Value<String> color;
  final Value<String?> description;
  final Value<String?> instructions;
  final Value<int> sortOrder;
  final Value<List<String>> teamIds;
  final Value<List<String>> memberIds;
  final Value<String> strategy;
  final Value<Object?> strategyConfig;
  final Value<String?> archivedAt;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const ResponsibilityDefinitionsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.description = const Value.absent(),
    this.instructions = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.teamIds = const Value.absent(),
    this.memberIds = const Value.absent(),
    this.strategy = const Value.absent(),
    this.strategyConfig = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResponsibilityDefinitionsCompanion.insert({
    required String id,
    required String label,
    required String icon,
    required String color,
    this.description = const Value.absent(),
    this.instructions = const Value.absent(),
    required int sortOrder,
    this.teamIds = const Value.absent(),
    this.memberIds = const Value.absent(),
    this.strategy = const Value.absent(),
    this.strategyConfig = const Value.absent(),
    this.archivedAt = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       icon = Value(icon),
       color = Value(color),
       sortOrder = Value(sortOrder),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ResponsibilityDefinitionRow> custom({
    Expression<String>? id,
    Expression<String>? label,
    Expression<String>? icon,
    Expression<String>? color,
    Expression<String>? description,
    Expression<String>? instructions,
    Expression<int>? sortOrder,
    Expression<String>? teamIds,
    Expression<String>? memberIds,
    Expression<String>? strategy,
    Expression<String>? strategyConfig,
    Expression<String>? archivedAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (description != null) 'description': description,
      if (instructions != null) 'instructions': instructions,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (teamIds != null) 'team_ids': teamIds,
      if (memberIds != null) 'member_ids': memberIds,
      if (strategy != null) 'strategy': strategy,
      if (strategyConfig != null) 'strategy_config': strategyConfig,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResponsibilityDefinitionsCompanion copyWith({
    Value<String>? id,
    Value<String>? label,
    Value<String>? icon,
    Value<String>? color,
    Value<String?>? description,
    Value<String?>? instructions,
    Value<int>? sortOrder,
    Value<List<String>>? teamIds,
    Value<List<String>>? memberIds,
    Value<String>? strategy,
    Value<Object?>? strategyConfig,
    Value<String?>? archivedAt,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return ResponsibilityDefinitionsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      sortOrder: sortOrder ?? this.sortOrder,
      teamIds: teamIds ?? this.teamIds,
      memberIds: memberIds ?? this.memberIds,
      strategy: strategy ?? this.strategy,
      strategyConfig: strategyConfig ?? this.strategyConfig,
      archivedAt: archivedAt ?? this.archivedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (teamIds.present) {
      map['team_ids'] = Variable<String>(
        $ResponsibilityDefinitionsTable.$converterteamIds.toSql(teamIds.value),
      );
    }
    if (memberIds.present) {
      map['member_ids'] = Variable<String>(
        $ResponsibilityDefinitionsTable.$convertermemberIds.toSql(
          memberIds.value,
        ),
      );
    }
    if (strategy.present) {
      map['strategy'] = Variable<String>(strategy.value);
    }
    if (strategyConfig.present) {
      map['strategy_config'] = Variable<String>(
        $ResponsibilityDefinitionsTable.$converterstrategyConfig.toSql(
          strategyConfig.value,
        ),
      );
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<String>(archivedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResponsibilityDefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('teamIds: $teamIds, ')
          ..write('memberIds: $memberIds, ')
          ..write('strategy: $strategy, ')
          ..write('strategyConfig: $strategyConfig, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SongsTable songs = $SongsTable(this);
  late final $FoldersTable folders = $FoldersTable(this);
  late final $ServicesTable services = $ServicesTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $AgendaEventsTable agendaEvents = $AgendaEventsTable(this);
  late final $ResponsibilityDefinitionsTable responsibilityDefinitions =
      $ResponsibilityDefinitionsTable(this);
  late final Index songsFolderIdx = Index(
    'songs_folder_idx',
    'CREATE INDEX songs_folder_idx ON songs (folder_id)',
  );
  late final Index songsUpdatedIdx = Index(
    'songs_updated_idx',
    'CREATE INDEX songs_updated_idx ON songs (updated_at)',
  );
  late final Index foldersParentIdx = Index(
    'folders_parent_idx',
    'CREATE INDEX folders_parent_idx ON folders (parent_id)',
  );
  late final Index servicesDateIdx = Index(
    'services_date_idx',
    'CREATE INDEX services_date_idx ON services (date)',
  );
  late final Index agendaDateIdx = Index(
    'agenda_date_idx',
    'CREATE INDEX agenda_date_idx ON agenda_events (date)',
  );
  late final Index responsibilityDefinitionsOrderIdx = Index(
    'responsibility_definitions_order_idx',
    'CREATE INDEX responsibility_definitions_order_idx ON responsibility_definitions (sort_order)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    songs,
    folders,
    services,
    collections,
    agendaEvents,
    responsibilityDefinitions,
    songsFolderIdx,
    songsUpdatedIdx,
    foldersParentIdx,
    servicesDateIdx,
    agendaDateIdx,
    responsibilityDefinitionsOrderIdx,
  ];
}

typedef $$SongsTableCreateCompanionBuilder = SongsCompanion Function({
  Value<bool> isDeleted,
  Value<bool> dirty,
  Value<String?> purgeAt,
  Value<String?> serverUpdatedAt,
  required String id,
  required String title,
  required String artist,
  required String content,
  Value<String?> folderId,
  required String path,
  Value<List<String>> tags,
  Value<int?> songNumber,
  required String createdAt,
  required String updatedAt,
  Value<String?> conflictDocument,
  Value<int> rowid,
});
typedef $$SongsTableUpdateCompanionBuilder = SongsCompanion Function({
  Value<bool> isDeleted,
  Value<bool> dirty,
  Value<String?> purgeAt,
  Value<String?> serverUpdatedAt,
  Value<String> id,
  Value<String> title,
  Value<String> artist,
  Value<String> content,
  Value<String?> folderId,
  Value<String> path,
  Value<List<String>> tags,
  Value<int?> songNumber,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> conflictDocument,
  Value<int> rowid,
});

class $$SongsTableFilterComposer extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
        column: $table.tags,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get songNumber => $composableBuilder(
    column: $table.songNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictDocument => $composableBuilder(
    column: $table.conflictDocument,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongsTableOrderingComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get songNumber => $composableBuilder(
    column: $table.songNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictDocument => $composableBuilder(
    column: $table.conflictDocument,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<String> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<int> get songNumber => $composableBuilder(
    column: $table.songNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get conflictDocument => $composableBuilder(
    column: $table.conflictDocument,
    builder: (column) => column,
  );
}

class $$SongsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongsTable,
          SongRow,
          $$SongsTableFilterComposer,
          $$SongsTableOrderingComposer,
          $$SongsTableAnnotationComposer,
          $$SongsTableCreateCompanionBuilder,
          $$SongsTableUpdateCompanionBuilder,
          (SongRow, BaseReferences<_$AppDatabase, $SongsTable, SongRow>),
          SongRow,
          PrefetchHooks Function()
        > {
  $$SongsTableTableManager(_$AppDatabase db, $SongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
                Value<int?> songNumber = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> conflictDocument = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                title: title,
                artist: artist,
                content: content,
                folderId: folderId,
                path: path,
                tags: tags,
                songNumber: songNumber,
                createdAt: createdAt,
                updatedAt: updatedAt,
                conflictDocument: conflictDocument,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                required String id,
                required String title,
                required String artist,
                required String content,
                Value<String?> folderId = const Value.absent(),
                required String path,
                Value<List<String>> tags = const Value.absent(),
                Value<int?> songNumber = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> conflictDocument = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion.insert(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                title: title,
                artist: artist,
                content: content,
                folderId: folderId,
                path: path,
                tags: tags,
                songNumber: songNumber,
                createdAt: createdAt,
                updatedAt: updatedAt,
                conflictDocument: conflictDocument,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongsTable, SongRow>(table),
                  BaseReferences<_$AppDatabase, $SongsTable, SongRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongsTable,
      SongRow,
      $$SongsTableFilterComposer,
      $$SongsTableOrderingComposer,
      $$SongsTableAnnotationComposer,
      $$SongsTableCreateCompanionBuilder,
      $$SongsTableUpdateCompanionBuilder,
      (SongRow, BaseReferences<_$AppDatabase, $SongsTable, SongRow>),
      SongRow,
      PrefetchHooks Function()
    >;
typedef $$FoldersTableCreateCompanionBuilder = FoldersCompanion Function({
  Value<bool> isDeleted,
  Value<bool> dirty,
  Value<String?> purgeAt,
  Value<String?> serverUpdatedAt,
  required String id,
  required String name,
  Value<String> color,
  Value<String> icon,
  Value<String?> parentId,
  Value<int> songCount,
  Value<int> folderCount,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$FoldersTableUpdateCompanionBuilder = FoldersCompanion Function({
  Value<bool> isDeleted,
  Value<bool> dirty,
  Value<String?> purgeAt,
  Value<String?> serverUpdatedAt,
  Value<String> id,
  Value<String> name,
  Value<String> color,
  Value<String> icon,
  Value<String?> parentId,
  Value<int> songCount,
  Value<int> folderCount,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

class $$FoldersTableFilterComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get songCount => $composableBuilder(
    column: $table.songCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get folderCount => $composableBuilder(
    column: $table.folderCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get songCount => $composableBuilder(
    column: $table.songCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get folderCount => $composableBuilder(
    column: $table.folderCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<String> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<int> get songCount =>
      $composableBuilder(column: $table.songCount, builder: (column) => column);

  GeneratedColumn<int> get folderCount => $composableBuilder(
    column: $table.folderCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoldersTable,
          FolderRow,
          $$FoldersTableFilterComposer,
          $$FoldersTableOrderingComposer,
          $$FoldersTableAnnotationComposer,
          $$FoldersTableCreateCompanionBuilder,
          $$FoldersTableUpdateCompanionBuilder,
          (FolderRow, BaseReferences<_$AppDatabase, $FoldersTable, FolderRow>),
          FolderRow,
          PrefetchHooks Function()
        > {
  $$FoldersTableTableManager(_$AppDatabase db, $FoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> songCount = const Value.absent(),
                Value<int> folderCount = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                name: name,
                color: color,
                icon: icon,
                parentId: parentId,
                songCount: songCount,
                folderCount: folderCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                required String id,
                required String name,
                Value<String> color = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> songCount = const Value.absent(),
                Value<int> folderCount = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion.insert(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                name: name,
                color: color,
                icon: icon,
                parentId: parentId,
                songCount: songCount,
                folderCount: folderCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoldersTable, FolderRow>(table),
                  BaseReferences<_$AppDatabase, $FoldersTable, FolderRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoldersTable,
      FolderRow,
      $$FoldersTableFilterComposer,
      $$FoldersTableOrderingComposer,
      $$FoldersTableAnnotationComposer,
      $$FoldersTableCreateCompanionBuilder,
      $$FoldersTableUpdateCompanionBuilder,
      (FolderRow, BaseReferences<_$AppDatabase, $FoldersTable, FolderRow>),
      FolderRow,
      PrefetchHooks Function()
    >;
typedef $$ServicesTableCreateCompanionBuilder = ServicesCompanion Function({
  Value<bool> isDeleted,
  Value<bool> dirty,
  Value<String?> purgeAt,
  Value<String?> serverUpdatedAt,
  required String id,
  required String name,
  required String date,
  Value<String?> notes,
  Value<List<ServiceElement>> elements,
  Value<bool> archived,
  Value<bool> draft,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$ServicesTableUpdateCompanionBuilder = ServicesCompanion Function({
  Value<bool> isDeleted,
  Value<bool> dirty,
  Value<String?> purgeAt,
  Value<String?> serverUpdatedAt,
  Value<String> id,
  Value<String> name,
  Value<String> date,
  Value<String?> notes,
  Value<List<ServiceElement>> elements,
  Value<bool> archived,
  Value<bool> draft,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

class $$ServicesTableFilterComposer
    extends Composer<_$AppDatabase, $ServicesTable> {
  $$ServicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<ServiceElement>,
    List<ServiceElement>,
    String
  >
  get elements => $composableBuilder(
    column: $table.elements,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get draft => $composableBuilder(
    column: $table.draft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServicesTableOrderingComposer
    extends Composer<_$AppDatabase, $ServicesTable> {
  $$ServicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get elements => $composableBuilder(
    column: $table.elements,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get draft => $composableBuilder(
    column: $table.draft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServicesTable> {
  $$ServicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<String> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<ServiceElement>, String> get elements =>
      $composableBuilder(column: $table.elements, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<bool> get draft =>
      $composableBuilder(column: $table.draft, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ServicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServicesTable,
          ServiceRow,
          $$ServicesTableFilterComposer,
          $$ServicesTableOrderingComposer,
          $$ServicesTableAnnotationComposer,
          $$ServicesTableCreateCompanionBuilder,
          $$ServicesTableUpdateCompanionBuilder,
          (
            ServiceRow,
            BaseReferences<_$AppDatabase, $ServicesTable, ServiceRow>,
          ),
          ServiceRow,
          PrefetchHooks Function()
        > {
  $$ServicesTableTableManager(_$AppDatabase db, $ServicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<List<ServiceElement>> elements = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool> draft = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServicesCompanion(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                name: name,
                date: date,
                notes: notes,
                elements: elements,
                archived: archived,
                draft: draft,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                required String id,
                required String name,
                required String date,
                Value<String?> notes = const Value.absent(),
                Value<List<ServiceElement>> elements = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<bool> draft = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ServicesCompanion.insert(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                name: name,
                date: date,
                notes: notes,
                elements: elements,
                archived: archived,
                draft: draft,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServicesTable, ServiceRow>(table),
                  BaseReferences<_$AppDatabase, $ServicesTable, ServiceRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServicesTable,
      ServiceRow,
      $$ServicesTableFilterComposer,
      $$ServicesTableOrderingComposer,
      $$ServicesTableAnnotationComposer,
      $$ServicesTableCreateCompanionBuilder,
      $$ServicesTableUpdateCompanionBuilder,
      (ServiceRow, BaseReferences<_$AppDatabase, $ServicesTable, ServiceRow>),
      ServiceRow,
      PrefetchHooks Function()
    >;
typedef $$CollectionsTableCreateCompanionBuilder =
    CollectionsCompanion Function({
      Value<bool> isDeleted,
      Value<bool> dirty,
      Value<String?> purgeAt,
      Value<String?> serverUpdatedAt,
      required String id,
      required String name,
      Value<String?> description,
      Value<String> color,
      Value<String> icon,
      Value<String?> image,
      Value<List<String>> songIds,
      Value<int> songCount,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$CollectionsTableUpdateCompanionBuilder =
    CollectionsCompanion Function({
      Value<bool> isDeleted,
      Value<bool> dirty,
      Value<String?> purgeAt,
      Value<String?> serverUpdatedAt,
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String> color,
      Value<String> icon,
      Value<String?> image,
      Value<List<String>> songIds,
      Value<int> songCount,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get songIds => $composableBuilder(
    column: $table.songIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get songCount => $composableBuilder(
    column: $table.songCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songIds => $composableBuilder(
    column: $table.songIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get songCount => $composableBuilder(
    column: $table.songCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<String> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get songIds =>
      $composableBuilder(column: $table.songIds, builder: (column) => column);

  GeneratedColumn<int> get songCount =>
      $composableBuilder(column: $table.songCount, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionsTable,
          CollectionRow,
          $$CollectionsTableFilterComposer,
          $$CollectionsTableOrderingComposer,
          $$CollectionsTableAnnotationComposer,
          $$CollectionsTableCreateCompanionBuilder,
          $$CollectionsTableUpdateCompanionBuilder,
          (
            CollectionRow,
            BaseReferences<_$AppDatabase, $CollectionsTable, CollectionRow>,
          ),
          CollectionRow,
          PrefetchHooks Function()
        > {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<List<String>> songIds = const Value.absent(),
                Value<int> songCount = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectionsCompanion(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                name: name,
                description: description,
                color: color,
                icon: icon,
                image: image,
                songIds: songIds,
                songCount: songCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<List<String>> songIds = const Value.absent(),
                Value<int> songCount = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CollectionsCompanion.insert(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                name: name,
                description: description,
                color: color,
                icon: icon,
                image: image,
                songIds: songIds,
                songCount: songCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CollectionsTable, CollectionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CollectionsTable,
                    CollectionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionsTable,
      CollectionRow,
      $$CollectionsTableFilterComposer,
      $$CollectionsTableOrderingComposer,
      $$CollectionsTableAnnotationComposer,
      $$CollectionsTableCreateCompanionBuilder,
      $$CollectionsTableUpdateCompanionBuilder,
      (
        CollectionRow,
        BaseReferences<_$AppDatabase, $CollectionsTable, CollectionRow>,
      ),
      CollectionRow,
      PrefetchHooks Function()
    >;
typedef $$AgendaEventsTableCreateCompanionBuilder =
    AgendaEventsCompanion Function({
      Value<bool> isDeleted,
      Value<bool> dirty,
      Value<String?> purgeAt,
      Value<String?> serverUpdatedAt,
      required String id,
      required String date,
      required String title,
      required String type,
      required String time,
      Value<int> durationMinutes,
      Value<String?> location,
      Value<String?> notes,
      Value<Object?> reminder,
      Value<String?> linkedServiceId,
      Value<Object?> responsibilities,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$AgendaEventsTableUpdateCompanionBuilder =
    AgendaEventsCompanion Function({
      Value<bool> isDeleted,
      Value<bool> dirty,
      Value<String?> purgeAt,
      Value<String?> serverUpdatedAt,
      Value<String> id,
      Value<String> date,
      Value<String> title,
      Value<String> type,
      Value<String> time,
      Value<int> durationMinutes,
      Value<String?> location,
      Value<String?> notes,
      Value<Object?> reminder,
      Value<String?> linkedServiceId,
      Value<Object?> responsibilities,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$AgendaEventsTableFilterComposer
    extends Composer<_$AppDatabase, $AgendaEventsTable> {
  $$AgendaEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Object?, Object, String> get reminder =>
      $composableBuilder(
        column: $table.reminder,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get linkedServiceId => $composableBuilder(
    column: $table.linkedServiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Object?, Object, String>
  get responsibilities => $composableBuilder(
    column: $table.responsibilities,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AgendaEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $AgendaEventsTable> {
  $$AgendaEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedServiceId => $composableBuilder(
    column: $table.linkedServiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responsibilities => $composableBuilder(
    column: $table.responsibilities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AgendaEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AgendaEventsTable> {
  $$AgendaEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<String> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object?, String> get reminder =>
      $composableBuilder(column: $table.reminder, builder: (column) => column);

  GeneratedColumn<String> get linkedServiceId => $composableBuilder(
    column: $table.linkedServiceId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Object?, String> get responsibilities =>
      $composableBuilder(
        column: $table.responsibilities,
        builder: (column) => column,
      );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AgendaEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AgendaEventsTable,
          AgendaEventRow,
          $$AgendaEventsTableFilterComposer,
          $$AgendaEventsTableOrderingComposer,
          $$AgendaEventsTableAnnotationComposer,
          $$AgendaEventsTableCreateCompanionBuilder,
          $$AgendaEventsTableUpdateCompanionBuilder,
          (
            AgendaEventRow,
            BaseReferences<_$AppDatabase, $AgendaEventsTable, AgendaEventRow>,
          ),
          AgendaEventRow,
          PrefetchHooks Function()
        > {
  $$AgendaEventsTableTableManager(_$AppDatabase db, $AgendaEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgendaEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AgendaEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgendaEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> time = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<Object?> reminder = const Value.absent(),
                Value<String?> linkedServiceId = const Value.absent(),
                Value<Object?> responsibilities = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AgendaEventsCompanion(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                date: date,
                title: title,
                type: type,
                time: time,
                durationMinutes: durationMinutes,
                location: location,
                notes: notes,
                reminder: reminder,
                linkedServiceId: linkedServiceId,
                responsibilities: responsibilities,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> isDeleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<String?> purgeAt = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                required String id,
                required String date,
                required String title,
                required String type,
                required String time,
                Value<int> durationMinutes = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<Object?> reminder = const Value.absent(),
                Value<String?> linkedServiceId = const Value.absent(),
                Value<Object?> responsibilities = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AgendaEventsCompanion.insert(
                isDeleted: isDeleted,
                dirty: dirty,
                purgeAt: purgeAt,
                serverUpdatedAt: serverUpdatedAt,
                id: id,
                date: date,
                title: title,
                type: type,
                time: time,
                durationMinutes: durationMinutes,
                location: location,
                notes: notes,
                reminder: reminder,
                linkedServiceId: linkedServiceId,
                responsibilities: responsibilities,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AgendaEventsTable, AgendaEventRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AgendaEventsTable,
                    AgendaEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AgendaEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AgendaEventsTable,
      AgendaEventRow,
      $$AgendaEventsTableFilterComposer,
      $$AgendaEventsTableOrderingComposer,
      $$AgendaEventsTableAnnotationComposer,
      $$AgendaEventsTableCreateCompanionBuilder,
      $$AgendaEventsTableUpdateCompanionBuilder,
      (
        AgendaEventRow,
        BaseReferences<_$AppDatabase, $AgendaEventsTable, AgendaEventRow>,
      ),
      AgendaEventRow,
      PrefetchHooks Function()
    >;
typedef $$ResponsibilityDefinitionsTableCreateCompanionBuilder =
    ResponsibilityDefinitionsCompanion Function({
      required String id,
      required String label,
      required String icon,
      required String color,
      Value<String?> description,
      Value<String?> instructions,
      required int sortOrder,
      Value<List<String>> teamIds,
      Value<List<String>> memberIds,
      Value<String> strategy,
      Value<Object?> strategyConfig,
      Value<String?> archivedAt,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$ResponsibilityDefinitionsTableUpdateCompanionBuilder =
    ResponsibilityDefinitionsCompanion Function({
      Value<String> id,
      Value<String> label,
      Value<String> icon,
      Value<String> color,
      Value<String?> description,
      Value<String?> instructions,
      Value<int> sortOrder,
      Value<List<String>> teamIds,
      Value<List<String>> memberIds,
      Value<String> strategy,
      Value<Object?> strategyConfig,
      Value<String?> archivedAt,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$ResponsibilityDefinitionsTableFilterComposer
    extends Composer<_$AppDatabase, $ResponsibilityDefinitionsTable> {
  $$ResponsibilityDefinitionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get teamIds => $composableBuilder(
    column: $table.teamIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get memberIds => $composableBuilder(
    column: $table.memberIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Object?, Object, String> get strategyConfig =>
      $composableBuilder(
        column: $table.strategyConfig,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ResponsibilityDefinitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ResponsibilityDefinitionsTable> {
  $$ResponsibilityDefinitionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teamIds => $composableBuilder(
    column: $table.teamIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberIds => $composableBuilder(
    column: $table.memberIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strategyConfig => $composableBuilder(
    column: $table.strategyConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResponsibilityDefinitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResponsibilityDefinitionsTable> {
  $$ResponsibilityDefinitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get teamIds =>
      $composableBuilder(column: $table.teamIds, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get memberIds =>
      $composableBuilder(column: $table.memberIds, builder: (column) => column);

  GeneratedColumn<String> get strategy =>
      $composableBuilder(column: $table.strategy, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Object?, String> get strategyConfig =>
      $composableBuilder(
        column: $table.strategyConfig,
        builder: (column) => column,
      );

  GeneratedColumn<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ResponsibilityDefinitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResponsibilityDefinitionsTable,
          ResponsibilityDefinitionRow,
          $$ResponsibilityDefinitionsTableFilterComposer,
          $$ResponsibilityDefinitionsTableOrderingComposer,
          $$ResponsibilityDefinitionsTableAnnotationComposer,
          $$ResponsibilityDefinitionsTableCreateCompanionBuilder,
          $$ResponsibilityDefinitionsTableUpdateCompanionBuilder,
          (
            ResponsibilityDefinitionRow,
            BaseReferences<
              _$AppDatabase,
              $ResponsibilityDefinitionsTable,
              ResponsibilityDefinitionRow
            >,
          ),
          ResponsibilityDefinitionRow,
          PrefetchHooks Function()
        > {
  $$ResponsibilityDefinitionsTableTableManager(
    _$AppDatabase db,
    $ResponsibilityDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResponsibilityDefinitionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ResponsibilityDefinitionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ResponsibilityDefinitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<List<String>> teamIds = const Value.absent(),
                Value<List<String>> memberIds = const Value.absent(),
                Value<String> strategy = const Value.absent(),
                Value<Object?> strategyConfig = const Value.absent(),
                Value<String?> archivedAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResponsibilityDefinitionsCompanion(
                id: id,
                label: label,
                icon: icon,
                color: color,
                description: description,
                instructions: instructions,
                sortOrder: sortOrder,
                teamIds: teamIds,
                memberIds: memberIds,
                strategy: strategy,
                strategyConfig: strategyConfig,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String label,
                required String icon,
                required String color,
                Value<String?> description = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                required int sortOrder,
                Value<List<String>> teamIds = const Value.absent(),
                Value<List<String>> memberIds = const Value.absent(),
                Value<String> strategy = const Value.absent(),
                Value<Object?> strategyConfig = const Value.absent(),
                Value<String?> archivedAt = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ResponsibilityDefinitionsCompanion.insert(
                id: id,
                label: label,
                icon: icon,
                color: color,
                description: description,
                instructions: instructions,
                sortOrder: sortOrder,
                teamIds: teamIds,
                memberIds: memberIds,
                strategy: strategy,
                strategyConfig: strategyConfig,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ResponsibilityDefinitionsTable,
                    ResponsibilityDefinitionRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ResponsibilityDefinitionsTable,
                    ResponsibilityDefinitionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ResponsibilityDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResponsibilityDefinitionsTable,
      ResponsibilityDefinitionRow,
      $$ResponsibilityDefinitionsTableFilterComposer,
      $$ResponsibilityDefinitionsTableOrderingComposer,
      $$ResponsibilityDefinitionsTableAnnotationComposer,
      $$ResponsibilityDefinitionsTableCreateCompanionBuilder,
      $$ResponsibilityDefinitionsTableUpdateCompanionBuilder,
      (
        ResponsibilityDefinitionRow,
        BaseReferences<
          _$AppDatabase,
          $ResponsibilityDefinitionsTable,
          ResponsibilityDefinitionRow
        >,
      ),
      ResponsibilityDefinitionRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SongsTableTableManager get songs =>
      $$SongsTableTableManager(_db, _db.songs);
  $$FoldersTableTableManager get folders =>
      $$FoldersTableTableManager(_db, _db.folders);
  $$ServicesTableTableManager get services =>
      $$ServicesTableTableManager(_db, _db.services);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$AgendaEventsTableTableManager get agendaEvents =>
      $$AgendaEventsTableTableManager(_db, _db.agendaEvents);
  $$ResponsibilityDefinitionsTableTableManager get responsibilityDefinitions =>
      $$ResponsibilityDefinitionsTableTableManager(
        _db,
        _db.responsibilityDefinitions,
      );
}
