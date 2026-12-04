import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/database.dart';
import '../domain/agenda_models.dart';

class AgendaRepository {
  AgendaRepository(this._db);

  final AppDatabase _db;

  Stream<List<AgendaEventRow>> watchAll({int limit = 200}) {
    final query = _db.select(_db.agendaEvents)
      ..where((t) => t.isDeleted.equals(false))
      ..orderBy([
        (t) => OrderingTerm.asc(t.date),
        (t) => OrderingTerm.asc(t.time),
      ])
      ..limit(limit);
    return query.watch();
  }

  Stream<AgendaEventRow?> watchEvent(String id) {
    return (_db.select(
      _db.agendaEvents,
    )..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Stream<List<AgendaResponsibilityDefinition>> watchDefinitions() {
    final query = _db.select(_db.responsibilityDefinitions)
      ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]);
    return query.watch().map(
      (rows) => rows
          .map(AgendaResponsibilityDefinition.fromRow)
          .toList(growable: false),
    );
  }
}

final agendaRepositoryProvider = Provider<AgendaRepository>((ref) {
  return AgendaRepository(ref.watch(databaseProvider));
});

final agendaEventsStreamProvider =
    StreamProvider.autoDispose<List<AgendaEventRow>>((ref) {
      return ref.watch(agendaRepositoryProvider).watchAll();
    });

final agendaEventByIdProvider = StreamProvider.autoDispose
    .family<AgendaEventRow?, String>((ref, id) {
      return ref.watch(agendaRepositoryProvider).watchEvent(id);
    });

final agendaResponsibilityDefinitionsProvider =
    StreamProvider.autoDispose<List<AgendaResponsibilityDefinition>>((ref) {
      return ref.watch(agendaRepositoryProvider).watchDefinitions();
    });
