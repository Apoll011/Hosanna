/// Domain models for the authenticated session, mirroring the Better Auth
/// `get-session` response surface actually used by the React app.
library;

import 'dart:convert';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.emailVerified = false,
    this.image,
  });

  final String id;
  final String name;
  final String email;
  final bool emailVerified;
  final String? image;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: (json['id'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    email: (json['email'] ?? '').toString(),
    emailVerified: json['emailVerified'] == true,
    image: json['image'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'emailVerified': emailVerified,
    if (image != null) 'image': image,
  };
}

/// The active organization (tenant). Only the fields needed by v1.
class Organization {
  const Organization({
    required this.id,
    required this.name,
    required this.slug,
    this.metadata,
    this.members = const [],
  });

  final String id;
  final String name;
  final String slug;

  final Map<String, dynamic>? metadata;
  final List<OrganizationMember> members;

  factory Organization.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'];
    return Organization(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      metadata: _parseMetadata(json['metadata']),
      members: rawMembers is List
          ? rawMembers
                .whereType<Map>()
                .map(
                  (member) => OrganizationMember.fromJson(
                    Map<String, dynamic>.from(member),
                  ),
                )
                .where((member) => member.id.isNotEmpty)
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    if (metadata != null) 'metadata': metadata,
    if (members.isNotEmpty)
      'members': members.map((member) => member.toJson()).toList(),
  };

  static Map<String, dynamic>? _parseMetadata(Object? raw) {
    if (raw == null) return null;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}

class OrganizationMember {
  const OrganizationMember({
    required this.id,
    required this.userId,
    required this.name,
    this.image,
  });

  final String id;
  final String userId;
  final String name;
  final String? image;

  factory OrganizationMember.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    final user = rawUser is Map ? Map<String, dynamic>.from(rawUser) : const {};
    return OrganizationMember(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      name: (user['name'] ?? json['name'] ?? '').toString(),
      image: user['image'] as String? ?? json['image'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'name': name,
    if (image != null) 'image': image,
  };
}

/// A pending invitation to join an organization, as returned by Better Auth's
/// `GET /organization/list-user-invitations`.
class OrganizationInvitation {
  const OrganizationInvitation({
    required this.id,
    required this.email,
    required this.role,
    required this.organizationId,
    this.organizationName,
    required this.inviterId,
    this.teamId,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String role;
  final String organizationId;
  final String? organizationName;
  final String inviterId;
  final String? teamId;
  final String status;
  final String expiresAt;
  final String createdAt;

  factory OrganizationInvitation.fromJson(Map<String, dynamic> json) {
    final nestedOrg = json['organization'];
    final nestedOrgName = nestedOrg is Map
        ? Map<String, dynamic>.from(nestedOrg)['name'] as String?
        : null;
    return OrganizationInvitation(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: _nonEmptyString(json['role']) ?? 'member',
      organizationId: (json['organizationId'] ?? '').toString(),
      organizationName: (json['organizationName'] as String?) ?? nestedOrgName,
      inviterId: (json['inviterId'] ?? '').toString(),
      teamId: json['teamId'] as String?,
      status: _nonEmptyString(json['status']) ?? 'pending',
      expiresAt: _dateString(json['expiresAt']),
      createdAt: _dateString(json['createdAt']),
    );
  }

  static String? _nonEmptyString(Object? value) {
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  static String _dateString(Object? value) {
    if (value is String) return value;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(
        value,
        isUtc: true,
      ).toIso8601String();
    }
    return '';
  }
}

class AuthSession {
  const AuthSession({
    required this.user,
    required this.sessionToken,
    this.activeOrganizationId,
    this.organization,
    this.expiresAt,
    this.fcm,
    this.notify = true,
  });

  final AuthUser user;

  /// Session token issued by the Better Auth bearer plugin
  /// (also persisted in secure storage and sent as `Authorization: Bearer`).
  final String sessionToken;

  final String? activeOrganizationId;
  final Organization? organization;
  final DateTime? expiresAt;

  /// FCM registration token for the device this session belongs to.
  ///
  /// Stored per Better Auth session (not on the user), because one account can
  /// be signed in on several devices, each with its own token. `null` when the
  /// session predates FCM support or the device has not registered a token
  /// yet, so callers must handle its absence.
  final String? fcm;

  /// Whether the server is allowed to push notifications to **this** session.
  ///
  /// This is independent of the OS notification permission. Defaults to `true`
  /// (Better Auth's `defaultValue`) and is forced to `true` when the server
  /// omits the field, since older sessions may not carry it.
  final bool notify;

  bool get hasValidToken => sessionToken.isNotEmpty;

  bool get isExpired =>
      expiresAt != null && !expiresAt!.isAfter(DateTime.now());

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final session = json['session'];
    final sessionMap = session is Map
        ? Map<String, dynamic>.from(session)
        : <String, dynamic>{};
    final rawUser = json['user'];
    final user = rawUser is Map
        ? AuthUser.fromJson(Map<String, dynamic>.from(rawUser))
        : const AuthUser(id: '', name: '', email: '');
    final rawOrg = json['organization'];
    final organization = rawOrg is Map
        ? Organization.fromJson(Map<String, dynamic>.from(rawOrg))
        : null;

    // `fcm`/`notify` are session additional fields. Read them from the nested
    // `session` object as well as the top level so a session round-tripped
    // through [toJson] keeps them.
    final fcm = sessionMap['fcm'] as String? ?? json['fcm'] as String?;
    final notify = sessionMap['notify'] as bool? ?? json['notify'] as bool?;
    final rawExpiresAt = sessionMap['expiresAt'] ?? json['expiresAt'];

    return AuthSession(
      user: user,
      sessionToken:
          (json['token'] as String?) ?? (sessionMap['token'] as String?) ?? '',
      activeOrganizationId:
          (sessionMap['activeOrganizationId'] as String?) ??
          (json['activeOrganizationId'] as String?),
      organization: organization,
      expiresAt: rawExpiresAt is String
          ? DateTime.tryParse(rawExpiresAt)
          : null,
      fcm: (fcm == null || fcm.isEmpty) ? null : fcm,
      notify: notify ?? true,
    );
  }

  /// Copies this session, replacing the per-session FCM fields.
  AuthSession copyWithFcm({String? fcm, bool? notify}) => AuthSession(
    user: user,
    sessionToken: sessionToken,
    activeOrganizationId: activeOrganizationId,
    organization: organization,
    expiresAt: expiresAt,
    fcm: fcm ?? this.fcm,
    notify: notify ?? this.notify,
  );

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'token': sessionToken,
    if (activeOrganizationId != null)
      'activeOrganizationId': activeOrganizationId,
    if (organization != null) 'organization': organization!.toJson(),
    if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
    if (fcm != null) 'fcm': fcm,
    'notify': notify,
  };
}
