import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_controller.dart';
import '../data/assignment_request_repository.dart';
import '../domain/assignment_request.dart';

@immutable
class AssignmentRequestsState {
  const AssignmentRequestsState({
    this.requests = const [],
    this.isLoading = true,
    this.hasLoaded = false,
    this.error,
    this.respondingKey,
    this.respondingStatus,
  });

  final List<AssignmentRequest> requests;
  final bool isLoading;
  final bool hasLoaded;
  final Object? error;

  /// Key of the request, or event group id, whose response is in flight.
  final String? respondingKey;

  /// Response being submitted for [respondingKey].
  final AssignmentResponseStatus? respondingStatus;

  bool get isResponding => respondingKey != null;

  bool isRespondingTo(String key) => respondingKey == key;

  bool isRespondingToEvent(String eventId) => respondingKey == eventId;

  List<AssignmentRequest> get pending => pendingAssignmentRequests(requests);

  List<AssignmentRequest> get history => assignmentRequestHistory(requests);

  List<AssignmentEventGroup> get pendingGroups =>
      pendingAssignmentEventGroups(requests);

  List<AssignmentEventGroup> get historyGroups => assignmentEventHistory(
    requests,
  );

  int get pendingCount => pending.length;

  AssignmentEventGroup? groupForEvent(String eventId) {
    for (final group in groupAssignmentRequests(requests)) {
      if (group.eventId == eventId) return group;
    }
    return null;
  }

  AssignmentRequestsState copyWith({
    List<AssignmentRequest>? requests,
    bool? isLoading,
    bool? hasLoaded,
    Object? error,
    bool clearError = false,
    String? respondingKey,
    AssignmentResponseStatus? respondingStatus,
    bool clearResponding = false,
  }) {
    return AssignmentRequestsState(
      requests: requests ?? this.requests,
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
      respondingKey: clearResponding
          ? null
          : (respondingKey ?? this.respondingKey),
      respondingStatus: clearResponding
          ? null
          : (respondingStatus ?? this.respondingStatus),
    );
  }
}

@immutable
class AssignmentGroupResponseResult {
  const AssignmentGroupResponseResult({
    required this.answeredCount,
    required this.remainingPendingCount,
    this.error,
  });

  final int answeredCount;
  final int remainingPendingCount;
  final Object? error;

  bool get hasError => error != null;

  bool get isComplete => remainingPendingCount == 0;
}

class AssignmentRequestsController
    extends StateNotifier<AssignmentRequestsState> {
  AssignmentRequestsController(this._repository, {bool autoLoad = true})
    : super(const AssignmentRequestsState()) {
    if (autoLoad) unawaited(load());
  }

  final AssignmentRequestRepository _repository;
  var _loadGeneration = 0;

  Future<void> load({bool silent = false}) async {
    final generation = ++_loadGeneration;
    if (!silent || !state.hasLoaded) {
      state = state.copyWith(isLoading: true, clearError: true);
    }
    try {
      final requests = await _repository.list();
      if (!mounted || generation != _loadGeneration) return;
      state = state.copyWith(
        requests: requests,
        isLoading: false,
        hasLoaded: true,
        clearError: true,
      );
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      state = state.copyWith(isLoading: false, error: error);
    }
  }

  /// Submits an accept/decline response for one request.
  ///
  /// The state only changes after the API confirms the write, so a failed
  /// request is never shown as accepted or declined. Returns null when the
  /// response was skipped (already answered, or another response is in flight).
  Future<AssignmentResponseStatus?> respond(
    AssignmentRequest request,
    AssignmentResponseStatus responseStatus,
  ) async {
    assert(!responseStatus.isPending, 'Respond with accept or decline');
    if (!request.responseStatus.isPending || state.isResponding) {
      return null;
    }

    state = state.copyWith(
      respondingKey: request.key,
      respondingStatus: responseStatus,
      clearError: true,
    );
    try {
      final persisted = await _repository.respond(
        eventId: request.eventId,
        responsibilityId: request.responsibilityId,
        responseStatus: responseStatus,
      );
      if (mounted) {
        _applyResponse(request.key, persisted);
        state = state.copyWith(clearResponding: true);
      }
      return persisted;
    } catch (_) {
      if (mounted) state = state.copyWith(clearResponding: true);
      rethrow;
    }
  }

  /// Submits one response for every pending responsibility in [group].
  ///
  /// Responses are sent sequentially because the suite API guards each write
  /// with the event's `updatedAt`; parallel writes for the same event conflict.
  /// Each confirmed write is kept if a later one fails, so a partial success is
  /// never rolled back locally. Returns null when skipped.
  Future<AssignmentGroupResponseResult?> respondGroup(
    AssignmentEventGroup group,
    AssignmentResponseStatus responseStatus,
  ) async {
    assert(!responseStatus.isPending, 'Respond with accept or decline');
    final pending = group.pendingResponsibilities;
    if (pending.isEmpty || state.isResponding) return null;

    state = state.copyWith(
      respondingKey: group.key,
      respondingStatus: responseStatus,
      clearError: true,
    );

    var answered = 0;
    Object? failure;
    for (final request in pending) {
      try {
        final persisted = await _repository.respond(
          eventId: request.eventId,
          responsibilityId: request.responsibilityId,
          responseStatus: responseStatus,
        );
        answered++;
        if (mounted) _applyResponse(request.key, persisted);
      } catch (error) {
        failure = error;
        break;
      }
    }

    final remaining = pending.length - answered;
    if (mounted) {
      state = state.copyWith(clearResponding: true);
    }
    return AssignmentGroupResponseResult(
      answeredCount: answered,
      remainingPendingCount: remaining,
      error: failure,
    );
  }

  void _applyResponse(String key, AssignmentResponseStatus persisted) {
    final respondedAt = DateTime.now().toUtc().toIso8601String();
    state = state.copyWith(
      requests: [
        for (final entry in state.requests)
          if (entry.key == key)
            entry.copyWith(responseStatus: persisted, responseAt: respondedAt)
          else
            entry,
      ],
    );
  }
}

final assignmentRequestsControllerProvider =
    StateNotifierProvider.autoDispose<
      AssignmentRequestsController,
      AssignmentRequestsState
    >((ref) {
      // Rebuild when the active organization changes so one church's inbox is
      // never shown against another church's session.
      ref.watch(
        authControllerProvider.select((state) => state.organization?.id),
      );
      return AssignmentRequestsController(
        ref.watch(assignmentRequestRepositoryProvider),
      );
    });
