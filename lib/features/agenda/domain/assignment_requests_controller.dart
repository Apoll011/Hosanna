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

  /// Key of the request whose response is currently being submitted.
  final String? respondingKey;

  /// Response being submitted for [respondingKey].
  final AssignmentResponseStatus? respondingStatus;

  bool get isResponding => respondingKey != null;

  bool isRespondingTo(String key) => respondingKey == key;

  List<AssignmentRequest> get pending => pendingAssignmentRequests(requests);

  List<AssignmentRequest> get history => assignmentRequestHistory(requests);

  int get pendingCount => pending.length;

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

  /// Submits an accept/decline response.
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
        final respondedAt = DateTime.now().toUtc().toIso8601String();
        state = state.copyWith(
          requests: [
            for (final entry in state.requests)
              if (entry.key == request.key)
                entry.copyWith(
                  responseStatus: persisted,
                  responseAt: respondedAt,
                )
              else
                entry,
          ],
          clearResponding: true,
        );
      }
      return persisted;
    } catch (_) {
      if (mounted) state = state.copyWith(clearResponding: true);
      rethrow;
    }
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
