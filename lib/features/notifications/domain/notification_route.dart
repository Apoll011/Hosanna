import '../../../app/launcher_links.dart';

/// go_router location that opens the mobile assignment-request inbox.
const String kAssignmentRequestsLocation = '/account/assignment-requests';

/// go_router location for one event's assignment detail page.
String assignmentRequestDetailLocation(String eventId) {
  return '$kAssignmentRequestsLocation/${Uri.encodeComponent(eventId)}';
}

/// Maps an FCM message's `data` payload to a go_router location.
///
/// Kept pure (no Firebase types, no async) so the routing rules are trivially
/// unit-testable. Returns null when the payload does not point anywhere we
/// know how to open, so the caller simply leaves the user where they are.
String? notificationTapLocation(Map<String, dynamic> data) {
  final type = _firstNonEmpty([data['type']])?.toLowerCase();
  if (type == 'assignment_removed' || type == 'assignment.removed') {
    return '/agenda';
  }

  if (type == 'assignment.requested' || type == 'assignment_requested') {
    final source = <String, Object?>{...data};
    final explicit = _firstNonEmpty([
      data['url'],
      data['link'],
      data['location'],
      data['href'],
    ]);
    if (explicit != null) {
      final uri = Uri.tryParse(explicit);
      if (uri != null) {
        for (final entry in uri.queryParameters.entries) {
          source.putIfAbsent(entry.key, () => entry.value);
        }
        final path = uri.path;
        if (_isAssignmentRequestsPath(path) &&
            path.length > '/account/assignment-requests'.length) {
          final rest = path.substring(
            path.indexOf('/account/assignment-requests') +
                '/account/assignment-requests'.length,
          );
          final segment = rest.split('/').where((part) => part.isNotEmpty);
          if (segment.isNotEmpty) {
            source.putIfAbsent('eventId', () => segment.first);
          }
        }
      }
    }
    return _assignmentRequestsLocation(source);
  }

  final explicit = _firstNonEmpty([
    data['url'],
    data['link'],
    data['location'],
    data['href'],
  ]);
  if (explicit != null) {
    final uri = Uri.tryParse(explicit);
    if (uri != null && uri.hasScheme) {
      final fromLauncherLink = launcherLinkLocation(uri);
      if (fromLauncherLink != null) return fromLauncherLink;
      final query = _withAssignmentData(uri.path, uri.queryParameters, data);
      final mappedPath = _mobilePath(uri.path, query);
      if (mappedPath != null) return mappedPath;
      if (_isOrgScopedPath(uri.path)) return null;
      if (uri.path.isNotEmpty && uri.path != '/') return uri.path;
    } else if (explicit.startsWith('/')) {
      final uri = Uri.tryParse(explicit);
      final path = uri?.path ?? explicit;
      final query = _withAssignmentData(
        path,
        uri?.queryParameters ?? const {},
        data,
      );
      final mappedPath = _mobilePath(path, query);
      if (mappedPath != null) return mappedPath;
      if (_isOrgScopedPath(path) || path == '/') return null;
      return explicit;
    }
  }

  final id = _firstNonEmpty([data['id'], data['songId'], data['serviceId']]);

  return switch (type) {
    'song' ||
    'song_added' ||
    'song_updated' => id != null ? '/songs/$id' : '/songs',
    'service' ||
    'service_added' ||
    'service_updated' => id != null ? '/services/$id' : '/services',
    'next_service' => '/services/next',
    'library' || 'songs' => '/songs',
    'services' => '/services',
    'folder' || 'folders' => '/folders',
    'metronome' => '/metronome',
    'circle_of_fifths' => '/circle-of-fifths',
    'settings' => '/settings',
    _ => null,
  };
}

bool _isAssignmentRequestsPath(String path) {
  final normalized = path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  return normalized == kAssignmentRequestsLocation ||
      normalized.startsWith('$kAssignmentRequestsLocation/');
}

Map<String, String> _withAssignmentData(
  String path,
  Map<String, String> query,
  Map<String, dynamic> data,
) {
  if (!_isAssignmentRequestsPath(path)) return query;
  final merged = Map<String, String>.from(query);
  final eventId = _firstNonEmpty([data['eventId'], data['event_id']]);
  final responsibilityId = _firstNonEmpty([
    data['responsibilityId'],
    data['responsibility_id'],
  ]);
  if (!merged.containsKey('eventId') && eventId != null) {
    merged['eventId'] = eventId;
  }
  if (!merged.containsKey('responsibilityId') && responsibilityId != null) {
    merged['responsibilityId'] = responsibilityId;
  }
  return merged;
}

/// Translates Auth/Studio deep-link paths into Flutter routes.
String? _mobilePath(String path, [Map<String, String> query = const {}]) {
  final normalized = path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  if (normalized == kAssignmentRequestsLocation) {
    return _assignmentRequestsLocation(query);
  }
  if (normalized.startsWith('$kAssignmentRequestsLocation/')) {
    final eventId = normalized
        .substring('$kAssignmentRequestsLocation/'.length)
        .split('/')
        .firstWhere((part) => part.isNotEmpty, orElse: () => '');
    if (eventId.isNotEmpty) {
      return _assignmentRequestsLocation({...query, 'eventId': eventId});
    }
  }
  if (normalized == '/events') return '/agenda';
  if (normalized.startsWith('/events/')) {
    return '/agenda/${normalized.substring('/events/'.length)}';
  }
  final orgEvent = RegExp(r'^/[^/]+/events(?:/(.+))?$').firstMatch(normalized);
  if (orgEvent != null) {
    final id = orgEvent.group(1);
    return id == null || id.isEmpty ? '/agenda' : '/agenda/$id';
  }
  return null;
}

/// True for Studio/Auth paths that start with an organization slug, such as
/// `/{slug}/events`. Those never map directly to a Flutter route.
bool _isOrgScopedPath(String path) {
  final segments = path
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .toList();
  if (segments.length < 2) return false;
  return !_appRoots.contains(segments.first);
}

const _appRoots = {
  'songs',
  'services',
  'folders',
  'collections',
  'settings',
  'agenda',
  'metronome',
  'circle-of-fifths',
  'tuner',
  'account',
  'events',
  'sign-in',
  'sign-up',
  'forgot-password',
  'reset-password',
  'verify-email',
  'two-factor',
  'onboarding',
  'setup',
  'splash',
};

String _assignmentRequestsLocation(Map<String, Object?> source) {
  final eventId = _firstNonEmpty([source['eventId'], source['event_id']]);
  final responsibilityId = _firstNonEmpty([
    source['responsibilityId'],
    source['responsibility_id'],
  ]);
  if (eventId != null) {
    final detail = assignmentRequestDetailLocation(eventId);
    if (responsibilityId == null) return detail;
    return Uri.parse(
      detail,
    ).replace(queryParameters: {'responsibilityId': responsibilityId}).toString();
  }
  return kAssignmentRequestsLocation;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return null;
}
