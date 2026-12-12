import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Typed REST facade aligned with `openapi/openapi.yaml` (operationIds).
///
/// Uses the shared [Dio] interceptors (cookies, bearer, captcha, User-Agent,
/// Origin) with [baseUrl] at [AppConfig.apiRoot]. Better Auth uses the shared
/// Dio pointed at [AppConfig.authBaseUrl] with absolute `/api/auth/...` paths.
///
/// Full `dart-dio` codegen lives under `tool/generate_openapi_client.sh` for
/// experimentation; the app compiles against this hand-maintained facade so
/// we are not blocked on generator/json_serializable quirks.
class HosannaApi {
  HosannaApi._({
    required this.replication,
    required this.annotations,
    required this.serviceNotes,
    required this.songImport,
    required this.ai,
    required this.assignmentRequests,
  });

  final ReplicationApi replication;
  final AnnotationsApi annotations;
  final ServiceNotesApi serviceNotes;
  final SongImportApi songImport;
  final AiApi ai;
  final AssignmentRequestsApi assignmentRequests;

  factory HosannaApi.fromSharedDio(Dio shared, {required AppConfig config}) {
    final apiRoot = config.apiRoot.replaceFirst(RegExp(r'/$'), '');
    final dio = Dio(shared.options.copyWith(baseUrl: apiRoot));
    dio.interceptors.addAll(shared.interceptors);
    return HosannaApi._(
      replication: ReplicationApi(dio),
      annotations: AnnotationsApi(dio),
      serviceNotes: ServiceNotesApi(dio),
      songImport: SongImportApi(dio),
      ai: AiApi(dio),
      assignmentRequests: AssignmentRequestsApi(dio),
    );
  }
}

/// Assignment-request inbox and response endpoint.
///
/// The payload shapes are defined by the suite OpenAPI contract; callers map
/// them into feature models so core stays free of feature imports.
class AssignmentRequestsApi {
  AssignmentRequestsApi(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listRequests() async {
    final res = await _dio.get<List<dynamic>>('/assignment-requests');
    return (res.data ?? const [])
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  Future<Map<String, dynamic>> respond({
    required String eventId,
    required String responsibilityId,
    required String responseStatus,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/assignment-requests/'
      '${Uri.encodeComponent(eventId)}/'
      '${Uri.encodeComponent(responsibilityId)}/respond',
      data: {'responseStatus': responseStatus},
    );
    return res.data ?? const {};
  }
}

const _kReplicationCollections = {
  'songs',
  'folders',
  'collections',
  'services',
  'agendaEvents',
  'responsibilityDefinitions',
};

/// Validates a replication resource name against the OpenAPI enum.
String replicationCollectionFor(String resourceName) {
  if (!_kReplicationCollections.contains(resourceName)) {
    throw ArgumentError.value(
      resourceName,
      'resourceName',
      'Unknown replication collection',
    );
  }
  return resourceName;
}

class ReplicationApi {
  ReplicationApi(this._dio);
  final Dio _dio;

  Future<PullResponse> pullCollection({
    required String collection,
    required PullRequest pullRequest,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/replication/$collection/pull',
      data: pullRequest.toJson(),
    );
    return PullResponse.fromJson(res.data ?? const {});
  }

  Future<List<Map<String, dynamic>>> pushCollection({
    required String collection,
    required List<ChangeRowBody> changeRows,
  }) async {
    final res = await _dio.post<List<dynamic>>(
      '/replication/$collection/push',
      data: {'changeRows': changeRows.map((c) => c.toJson()).toList()},
    );
    final raw = res.data ?? const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}

class AnnotationsApi {
  AnnotationsApi(this._dio);
  final Dio _dio;

  Future<Response<AnnotationPayload?>> getAnnotation({
    required String serviceId,
    required String songId,
    Map<String, dynamic>? headers,
    ValidateStatus? validateStatus,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/annotation/services/$serviceId/songs/$songId/annotation',
      options: Options(headers: headers, validateStatus: validateStatus),
    );
    final raw = res.data;
    return Response<AnnotationPayload?>(
      data: raw == null ? null : AnnotationPayload.fromJson(raw),
      headers: res.headers,
      requestOptions: res.requestOptions,
      statusCode: res.statusCode,
      statusMessage: res.statusMessage,
      isRedirect: res.isRedirect,
      redirects: res.redirects,
      extra: res.extra,
    );
  }

  Future<Response<AnnotationWriteResult>> putAnnotation({
    required String serviceId,
    required String songId,
    required String canvasDataBase64,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/annotation/services/$serviceId/songs/$songId/annotation',
      data: {'canvasDataBase64': canvasDataBase64},
    );
    return Response<AnnotationWriteResult>(
      data: AnnotationWriteResult.fromJson(res.data ?? const {}),
      headers: res.headers,
      requestOptions: res.requestOptions,
      statusCode: res.statusCode,
      statusMessage: res.statusMessage,
      isRedirect: res.isRedirect,
      redirects: res.redirects,
      extra: res.extra,
    );
  }
}

class ServiceNotesApi {
  ServiceNotesApi(this._dio);
  final Dio _dio;

  Future<List<ServiceNoteDto>> listServiceNotes({
    required String id,
    String? elementId,
    String? scope,
  }) async {
    final res = await _dio.get<List<dynamic>>(
      '/services/$id/notes',
      queryParameters: {'elementId': ?elementId, 'scope': ?scope},
    );
    return (res.data ?? const [])
        .whereType<Map>()
        .map((e) => ServiceNoteDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<ServiceNoteDto> createServiceNote({
    required String id,
    required String body,
    String? elementId,
    bool private = false,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/services/$id/notes',
      data: {'body': body, 'elementId': ?elementId, 'private': private},
    );
    return ServiceNoteDto.fromJson(res.data ?? const {});
  }

  Future<ServiceNoteDto> updateServiceNote({
    required String id,
    required String noteId,
    String? body,
    bool? private,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/services/$id/notes/$noteId',
      data: {'body': ?body, 'private': ?private},
    );
    return ServiceNoteDto.fromJson(res.data ?? const {});
  }

  Future<void> deleteServiceNote({
    required String id,
    required String noteId,
  }) async {
    await _dio.delete<void>('/services/$id/notes/$noteId');
  }
}

/// Logos AI sheet-music → ChordPro draft jobs.
class AiApi {
  AiApi(this._dio);
  final Dio _dio;

  /// `GET /ai/settings` — public org AI config (no API key).
  ///
  /// Requires `ai.use`. Callers should treat errors as "not ready".
  Future<AiSettingsPublic> getSettings() async {
    final res = await _dio.get<Map<String, dynamic>>('/ai/settings');
    return AiSettingsPublic.fromJson(res.data ?? const {});
  }
}

class AiSettingsPublic {
  const AiSettingsPublic({required this.enabled, required this.configured});

  final bool enabled;
  final bool configured;

  /// Same readiness gate as Studio: key present and feature toggled on.
  bool get ready => configured && enabled;

  factory AiSettingsPublic.fromJson(Map<String, dynamic> json) =>
      AiSettingsPublic(
        enabled: json['enabled'] == true,
        configured: json['configured'] == true,
      );
}

class SongImportApi {
  SongImportApi(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> createJob({
    required String sourceType,
    required String imageBase64,
    required String imageMimeType,
    List<String>? imagesBase64,
    List<String>? imageMimeTypes,
    String? pdfBase64,
    String? fileName,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/songs/import/jobs',
      data: {
        'sourceType': sourceType,
        'imageBase64': imageBase64,
        'imageMimeType': imageMimeType,
        if (imagesBase64 != null && imagesBase64.isNotEmpty)
          'imagesBase64': imagesBase64,
        if (imageMimeTypes != null && imageMimeTypes.isNotEmpty)
          'imageMimeTypes': imageMimeTypes,
        'pdfBase64': ?pdfBase64,
        'fileName': ?fileName,
      },
      options: Options(
        // Create returns immediately (202); still allow slow uploads.
        sendTimeout: const Duration(minutes: 2),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> getJob(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('/songs/import/jobs/$id');
    return res.data ?? const {};
  }

  Future<Map<String, dynamic>> cancelJob(String id) async {
    final res = await _dio.delete<Map<String, dynamic>>(
      '/songs/import/jobs/$id',
    );
    return res.data ?? const {};
  }
}

// --- DTOs (OpenAPI schemas used by migrated call sites) --------------------

class PullRequest {
  const PullRequest({this.checkpoint, this.limit});
  final Map<String, dynamic>? checkpoint;
  final int? limit;

  Map<String, dynamic> toJson() => {
    if (checkpoint != null) 'checkpoint': checkpoint,
    if (limit != null) 'limit': limit,
  };
}

class PullResponse {
  const PullResponse({required this.documents, this.checkpoint});
  final List<Map<String, dynamic>> documents;
  final Map<String, dynamic>? checkpoint;

  factory PullResponse.fromJson(Map<String, dynamic> json) {
    final docs = json['documents'];
    return PullResponse(
      documents: docs is List
          ? docs
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList()
          : const [],
      checkpoint: json['checkpoint'] is Map
          ? Map<String, dynamic>.from(json['checkpoint'] as Map)
          : null,
    );
  }
}

class ChangeRowBody {
  const ChangeRowBody({
    required this.newDocumentState,
    this.assumedMasterState,
  });
  final Map<String, dynamic> newDocumentState;
  final Map<String, dynamic>? assumedMasterState;

  Map<String, dynamic> toJson() => {
    'newDocumentState': newDocumentState,
    if (assumedMasterState != null) 'assumedMasterState': assumedMasterState,
  };
}

class AnnotationPayload {
  const AnnotationPayload({
    this.canvasDataBase64,
    this.updatedAt,
    this.updatedById,
    this.revision,
  });

  final String? canvasDataBase64;
  final DateTime? updatedAt;
  final String? updatedById;
  final int? revision;

  factory AnnotationPayload.fromJson(Map<String, dynamic> json) {
    return AnnotationPayload(
      canvasDataBase64: json['canvasDataBase64'] as String?,
      updatedAt: _parseDate(json['updatedAt']),
      updatedById: json['updatedById'] as String?,
      revision: (json['revision'] as num?)?.toInt(),
    );
  }
}

class AnnotationWriteResult {
  const AnnotationWriteResult({
    this.updatedAt,
    this.updatedById,
    this.revision,
  });

  final DateTime? updatedAt;
  final String? updatedById;
  final int? revision;

  factory AnnotationWriteResult.fromJson(Map<String, dynamic> json) {
    return AnnotationWriteResult(
      updatedAt: _parseDate(json['updatedAt']),
      updatedById: json['updatedById'] as String?,
      revision: (json['revision'] as num?)?.toInt(),
    );
  }
}

class ServiceNoteDto {
  const ServiceNoteDto({
    this.id,
    this.serviceId,
    this.elementId,
    this.body,
    this.private,
    this.author,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String? serviceId;
  final String? elementId;
  final String? body;
  final bool? private;
  final ServiceNoteAuthorDto? author;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ServiceNoteDto.fromJson(Map<String, dynamic> json) {
    final author = json['author'];
    return ServiceNoteDto(
      id: json['id'] as String?,
      serviceId: json['serviceId'] as String?,
      elementId: json['elementId'] as String?,
      body: json['body'] as String?,
      private: json['private'] as bool?,
      author: author is Map
          ? ServiceNoteAuthorDto.fromJson(Map<String, dynamic>.from(author))
          : null,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }
}

class ServiceNoteAuthorDto {
  const ServiceNoteAuthorDto({this.id, this.name, this.image});
  final String? id;
  final String? name;
  final String? image;

  factory ServiceNoteAuthorDto.fromJson(Map<String, dynamic> json) {
    return ServiceNoteAuthorDto(
      id: json['id'] as String?,
      name: json['name'] as String?,
      image: json['image'] as String?,
    );
  }
}

DateTime? _parseDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}
