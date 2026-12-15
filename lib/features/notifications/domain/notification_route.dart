import '../../../app/launcher_links.dart';

/// go_router location that opens the mobile assignment-request inbox.
const String kAssignmentRequestsLocation = '/account/assignment-requests';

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
      final mappedPath = _mobilePath(uri.path, uri.queryParameters);
      if (mappedPath != null) return mappedPath;
      if (_isOrgScopedPath(uri.path)) return null;
      if (uri.path.isNotEmpty && uri.path != '/') return uri.path;
    } else if (explicit.startsWith('/')) {
      final uri = Uri.tryParse(explicit);
      final path = uri?.path ?? explicit;
      final mappedPath = _mobilePath(path, uri?.queryParameters ?? const {});
      if (mappedPath != null) return mappedPath;
      if (_isOrgScopedPath(path) || path == '/') return null;
      return explicit;
    }
  }

  final id = _firstNonEmpty([data['id'], data['songId'], data['serviceId']]);

  return switch (type) {
    'assignment.requested' ||
    'assignment_requested' => _assignmentRequestsLocation(data),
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

/// Translates Auth/Studio deep-link paths into Flutter routes.
String? _mobilePath(String path, [Map<String, String> query = const {}]) {
  final normalized = path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  if (normalized == '/account/assignment-requests') {
    return _assignmentRequestsLocation(query);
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
  final query = <String, String>{};
  final eventId = _firstNonEmpty([source['eventId'], source['event_id']]);
  final responsibilityId = _firstNonEmpty([
    source['responsibilityId'],
    source['responsibility_id'],
  ]);
  if (eventId != null) query['eventId'] = eventId;
  if (responsibilityId != null) query['responsibilityId'] = responsibilityId;
  return Uri(
    path: kAssignmentRequestsLocation,
    queryParameters: query.isEmpty ? null : query,
  ).toString();
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return null;
}
