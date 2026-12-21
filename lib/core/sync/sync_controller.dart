import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/providers.dart';
import '../db/database.dart';
import '../network/api_exception.dart';
import 'adapters.dart';
import 'purge_expired_trash.dart';
import 'replication_engine.dart';

enum SyncStatus { idle, syncing, synced, error, offline }

class SyncState {
  const SyncState({
    this.status = SyncStatus.idle,
    this.lastSyncedAt,
    this.errorMessage,
  });

  final SyncStatus status;
  final DateTime? lastSyncedAt;
  final String? errorMessage;

  bool get isSyncing => status == SyncStatus.syncing;

  SyncState copyWith({
    SyncStatus? status,
    DateTime? lastSyncedAt,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SyncState(
      status: status ?? this.status,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SyncController extends StateNotifier<SyncState> {
  SyncController(this._engine, this._prefs, this._db, this._clearLocalData)
    : super(const SyncState());

  static const _lastSyncedKey = 'sync.lastSyncedAt';

  /// Org id whose rows/checkpoints currently live in the local DB. Cleared on
  /// sign-out and at the start of every wipe+pull so a partial reset never
  /// looks "caught up" for the wrong (or incomplete) tenant.
  static const _localOrgKey = 'sync.localOrganizationId';

  /// One-shot flag: after upgrading to org-scoped checkpoints we force a full
  /// wipe+pull once so a leftover global cursor cannot keep hiding older rows.
  static const _checkpointSchemeKey = 'sync.checkpointScheme';
  static const _checkpointSchemeVersion = 2;
  static const _serviceDraftSchemeKey = 'sync.serviceDraftScheme';
  static const _serviceDraftSchemeVersion = 1;

  final ReplicationEngine _engine;
  final SharedPreferences _prefs;
  final AppDatabase _db;
  final Future<void> Function() _clearLocalData;

  /// Bumped on every org-switch reset. In-flight sync/reset work that sees a
  /// newer epoch aborts so a fast A→B→C switch cannot leave B's rows under C.
  int _orgEpoch = 0;

  /// Serializes sync/reset so clear+pull never interleave across switches.
  Future<void> _chain = Future<void>.value();

  DateTime? get lastSyncedAt => state.lastSyncedAt;

  /// Organization the local DB/checkpoints currently belong to, if any.
  String? get localOrganizationId => _prefs.getString(_localOrgKey);

  /// True when local tenant state must be wiped before syncing [organizationId]
  /// (different org, no successful bind yet, or checkpoint-scheme migration).
  bool needsResetFor(String organizationId) {
    if (localOrganizationId != organizationId) return true;
    if (_prefs.getInt(_checkpointSchemeKey) != _checkpointSchemeVersion) {
      return true;
    }
    return false;
  }

  void restore() {
    final millis = _prefs.getInt(_lastSyncedKey);
    if (millis != null) {
      state = state.copyWith(
        lastSyncedAt: DateTime.fromMillisecondsSinceEpoch(millis),
      );
    }
    // Drop pre-scoping cursors immediately so a resume sync cannot continue
    // from a cursor that advanced while local rows were missing.
    unawaited(_engine.clearLegacyCheckpoints());
  }

  /// Completes when the sync/reset queue is idle (including work scheduled
  /// during this call's turn of the event loop via [Future.microtask]).
  Future<void> waitUntilIdle() => _chain;

  bool _isCurrent(int epoch) => epoch == _orgEpoch;

  Future<void> _enqueue(Future<void> Function() op) {
    final run = _chain.then((_) => op());
    // Keep the chain alive after errors so later ops still run.
    _chain = run.catchError((Object _) {});
    return run;
  }

  /// Aborts in-flight sync/reset work and waits for the queue to drain.
  ///
  /// Call this *before* `setActiveOrganization` so a still-running push/pull
  /// cannot write the previous church's rows/checkpoints against the new
  /// tenant cookie.
  Future<void> prepareOrganizationSwitch() {
    final epoch = ++_orgEpoch;
    return _enqueue(() async {
      if (!_isCurrent(epoch)) return;
      // Barrier only — the auth listener enqueues the real wipe+pull once the
      // new organization is resolved.
      if (state.isSyncing) {
        state = state.copyWith(status: SyncStatus.idle);
      }
    });
  }

  /// Wipes replicated rows, checkpoints, and the local-org binding. Used on
  /// sign-out so the next sign-in cannot incremental-sync from a foreign or
  /// half-written cursor (which previously survived across sessions).
  Future<void> clearLocalTenantState() {
    final epoch = ++_orgEpoch;
    return _enqueue(() => _clearLocalTenantBody(epoch));
  }

  Future<void> _clearLocalTenantBody(int epoch) async {
    if (!_isCurrent(epoch)) return;
    _engine.bindOrganization(null);
    await _clearLocalData();
    if (!_isCurrent(epoch)) return;
    await _engine.clearAllCheckpoints();
    await _prefs.remove(_lastSyncedKey);
    await _prefs.remove(_localOrgKey);
    if (!_isCurrent(epoch)) return;
    state = const SyncState();
  }

  /// Full push + pull cycle for every replicated resource.
  ///
  /// Push runs first (same order as Studio) so local edits are uploaded before
  /// a pull can apply an older server snapshot over dirty rows.
  ///
  /// Only safe when [localOrganizationId] already matches the active org —
  /// otherwise call [resetForOrganizationSwitch].
  Future<void> syncAll({String? organizationId}) {
    final epoch = _orgEpoch;
    return _enqueue(() => _syncAllBody(epoch, organizationId));
  }

  Future<void> _syncAllBody(int epoch, String? organizationId) async {
    // An org switch started after this sync was requested — skip so we do not
    // push the previous church's dirty rows into the new tenant.
    if (!_isCurrent(epoch)) return;

    final orgId = organizationId ?? localOrganizationId;
    if (orgId != null && needsResetFor(orgId)) {
      // Heal stuck installs (legacy global cursor / unbound local org) with a
      // full wipe+pull instead of an incremental resume.
      await _resetBody(epoch, orgId);
      return;
    }

    if (orgId != null) {
      _engine.bindOrganization(orgId);
    }
    await _engine.clearLegacyCheckpoints();
    if (orgId != null &&
        _prefs.getInt(_serviceDraftSchemeKey) != _serviceDraftSchemeVersion) {
      await _engine.clearCheckpoint('services');
    }

    // Checkpoint without rows = cursor advanced while the DB was empty. Drop
    // the cursor and pull from scratch rather than only fetching "newer" docs.
    if (await _hasOrphanedCheckpoints()) {
      await _engine.clearAllCheckpoints();
    }

    state = state.copyWith(status: SyncStatus.syncing, clearError: true);

    try {
      await _engine.pushAll(shouldContinue: () => _isCurrent(epoch));
      if (!_isCurrent(epoch)) return;
      await _engine.pullAll(shouldContinue: () => _isCurrent(epoch));
      if (!_isCurrent(epoch)) return;
      await purgeExpiredTrash(_db);
      if (!_isCurrent(epoch)) return;

      final now = DateTime.now();
      await _prefs.setInt(_lastSyncedKey, now.millisecondsSinceEpoch);
      await _prefs.setInt(_checkpointSchemeKey, _checkpointSchemeVersion);
      await _prefs.setInt(
        _serviceDraftSchemeKey,
        _serviceDraftSchemeVersion,
      );
      if (!_isCurrent(epoch)) return;
      state = state.copyWith(status: SyncStatus.synced, lastSyncedAt: now);
    } on ApiException catch (e) {
      if (!_isCurrent(epoch)) return;
      state = state.copyWith(
        status: e.isNetworkError ? SyncStatus.offline : SyncStatus.error,
        errorMessage: e.message,
      );
    } catch (e) {
      if (!_isCurrent(epoch)) return;
      state = state.copyWith(
        status: SyncStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Clears local tenant data + checkpoints, then pulls (and only then pushes)
  /// for the newly active organization. Call this on org switch / sign-in when
  /// [needsResetFor] is true.
  ///
  /// Safe under rapid switching: each call bumps an epoch, work is serialized,
  /// and superseded epochs exit without writing a "synced" result for a stale
  /// tenant. Unlike the previous `if (isSyncing) return`, a switch while a
  /// sync is running is never dropped.
  Future<void> resetForOrganizationSwitch({String? organizationId}) {
    final epoch = ++_orgEpoch;
    return _enqueue(() => _resetBody(epoch, organizationId));
  }

  Future<void> _resetBody(int epoch, String? organizationId) async {
    // A newer switch was already queued after us — skip this entire reset.
    if (!_isCurrent(epoch)) return;

    state = state.copyWith(status: SyncStatus.syncing, clearError: true);
    try {
      // Invalidate the bind up front so a crash / abort mid-pull never looks
      // like a successful sync for this (or the previous) org.
      await _prefs.remove(_localOrgKey);

      // Wipe first so the UI stops showing the previous church immediately.
      await _clearLocalData();
      if (!_isCurrent(epoch)) return;

      // Bind before clear/pull so we drop this org's scoped keys and never
      // read another tenant's cursor.
      _engine.bindOrganization(organizationId);
      await _engine.clearAllCheckpoints();
      await _prefs.remove(_lastSyncedKey);
      if (!_isCurrent(epoch)) return;

      // Empty local DB after org switch — pull the new tenant from a null
      // checkpoint (clearAllCheckpoints above). Do not resume any prior cursor.
      await _engine.pullAll(shouldContinue: () => _isCurrent(epoch));
      if (!_isCurrent(epoch)) return;

      await purgeExpiredTrash(_db);
      if (!_isCurrent(epoch)) return;

      await _engine.pushAll(shouldContinue: () => _isCurrent(epoch));
      if (!_isCurrent(epoch)) return;

      final now = DateTime.now();
      await _prefs.setInt(_lastSyncedKey, now.millisecondsSinceEpoch);
      await _prefs.setInt(_checkpointSchemeKey, _checkpointSchemeVersion);
      await _prefs.setInt(
        _serviceDraftSchemeKey,
        _serviceDraftSchemeVersion,
      );
      if (organizationId != null && organizationId.isNotEmpty) {
        await _prefs.setString(_localOrgKey, organizationId);
      }
      if (!_isCurrent(epoch)) return;
      state = state.copyWith(status: SyncStatus.synced, lastSyncedAt: now);
    } on ApiException catch (e) {
      if (!_isCurrent(epoch)) return;
      state = state.copyWith(
        status: e.isNetworkError ? SyncStatus.offline : SyncStatus.error,
        errorMessage: e.message,
      );
    } catch (e) {
      if (!_isCurrent(epoch)) return;
      state = state.copyWith(
        status: SyncStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// True when a checkpoint exists but the songs table is empty — the classic
  /// "advanced cursor, missing catalog" failure mode after a bad org switch.
  Future<bool> _hasOrphanedCheckpoints() async {
    if (!_engine.hasAnyCheckpoint) return false;
    final row = await _db
        .customSelect('SELECT COUNT(*) AS c FROM songs')
        .getSingle();
    return row.read<int>('c') == 0;
  }
}

final replicationAdaptersProvider = Provider<List<ReplicationAdapter>>((ref) {
  final db = ref.watch(databaseProvider);
  return [
    SongReplicationAdapter(db),
    FolderReplicationAdapter(db),
    CollectionReplicationAdapter(db),
    // Services before agendaEvents (FK: linkedServiceId).
    ServiceReplicationAdapter(db),
    ResponsibilityDefinitionReplicationAdapter(db),
    AgendaEventReplicationAdapter(db),
  ];
});

final replicationEngineProvider = Provider<ReplicationEngine>((ref) {
  return ReplicationEngine(
    api: ref.watch(hosannaApiProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    adapters: ref.watch(replicationAdaptersProvider),
  );
});

final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>(
  (ref) {
    final db = ref.watch(databaseProvider);
    return SyncController(
      ref.watch(replicationEngineProvider),
      ref.watch(sharedPreferencesProvider),
      db,
      () => db.clearAllReplicatedData(),
    );
  },
);
