import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/hosanna_api.dart';
import '../domain/assignment_request.dart';

abstract class AssignmentRequestRepository {
  Future<List<AssignmentRequest>> list();

  Future<AssignmentResponseStatus> respond({
    required String eventId,
    required String responsibilityId,
    required AssignmentResponseStatus responseStatus,
  });
}

/// REST client for the suite assignment-request inbox.
///
/// Responses are always persisted by the API first; this client never keeps a
/// separate mobile-only response state.
class ApiAssignmentRequestRepository implements AssignmentRequestRepository {
  ApiAssignmentRequestRepository(this._api);

  final HosannaApi _api;

  @override
  Future<List<AssignmentRequest>> list() async {
    try {
      final rows = await _api.assignmentRequests.listRequests();
      return rows.map(AssignmentRequest.fromJson).toList();
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  @override
  Future<AssignmentResponseStatus> respond({
    required String eventId,
    required String responsibilityId,
    required AssignmentResponseStatus responseStatus,
  }) async {
    try {
      final json = await _api.assignmentRequests.respond(
        eventId: eventId,
        responsibilityId: responsibilityId,
        responseStatus: responseStatus.wireValue,
      );
      return AssignmentResponseStatus.parse(json['responseStatus']);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}

final assignmentRequestRepositoryProvider =
    Provider<AssignmentRequestRepository>((ref) {
      return ApiAssignmentRequestRepository(ref.watch(hosannaApiProvider));
    });
