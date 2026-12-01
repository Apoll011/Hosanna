import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/auth/social_auth_provider.dart';
import '../../../core/auth/two_factor_required_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

const String kCurrentTermsVersion = '2026-11-24';

class SignUpResult {
  const SignUpResult({required this.user, this.session});

  final AuthUser user;
  final AuthSession? session;
}

/// Thin client over Better Auth's `/api/auth/*` REST surface.
///
/// The React app uses `better-auth/client` + `@hosanna/shared`'s `ApiClient`;
/// here we call the same endpoints through Dio. Hand-rolled rather than using
/// `flutter_better_auth` because this app needs (a) per-request Turnstile
/// captcha injection, (b) the bearer `set-auth-token` + cookie session combo,
/// and (c) the organization-plugin endpoints — none of which the pub package
/// covers cleanly.
class AuthRepository {
  AuthRepository(this._dio, {this._cookieJar});

  final Dio _dio;
  final CookieJar? _cookieJar;

  // ── Session ──────────────────────────────────────────────────────────────

  /// GET /api/auth/get-session → `{session, user}` or `null`.
  Future<AuthSession?> getSession() async {
    try {
      final res = await _dio.get<dynamic>('/api/auth/get-session');
      final data = res.data;
      if (data == null) return null;
      if (data is Map && (data['session'] == null || data['user'] == null)) {
        return null;
      }
      return AuthSession.fromJson(_asMap(data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return null;
      throw toApiException(e);
    }
  }

  Future<AuthSession> signIn({
    required String email,
    required String password,
    String? captchaToken,
    String? appCheckToken,
    String? fcm,
    bool? notify,
  }) async {
    return _requireToken(
      await _authRequest(
        () => _dio.post<dynamic>(
          '/api/auth/sign-in/email',
          // The `fcm`/`notify` session additional fields are written onto the
          // session this call creates, so they belong to the new device session.
          data: {
            'email': email,
            'password': password,
            'fcm': ?fcm,
            'notify': ?notify,
          },
          options: _verificationOptions(
            captchaToken: captchaToken,
            appCheckToken: appCheckToken,
          ),
        ),
      ),
    );
  }

  Future<AuthSession> verifyTwoFactor({
    required TwoFactorMethod method,
    required String code,
  }) async {
    final path = switch (method) {
      TwoFactorMethod.totp => '/api/auth/two-factor/verify-totp',
      TwoFactorMethod.otp => '/api/auth/two-factor/verify-otp',
      TwoFactorMethod.backup => '/api/auth/two-factor/verify-backup-code',
    };
    return _requireToken(
      await _authRequest(
        () => _dio.post<dynamic>(path, data: {'code': code.trim()}),
      ),
    );
  }

  Future<void> sendTwoFactorOtp() => _guard(
    () => _dio.post<dynamic>('/api/auth/two-factor/send-otp', data: {}),
  );

  Future<SignUpResult> signUp({
    required String name,
    required String email,
    required String password,
    String? captchaToken,
    String? appCheckToken,
    String? fcm,
    bool? notify,
    String termsAcceptedVersion = kCurrentTermsVersion,
  }) async {
    try {
      final res = await _dio.post<dynamic>(
        '/api/auth/sign-up/email',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'termsAcceptedVersion': termsAcceptedVersion,
          'fcm': ?fcm,
          'notify': ?notify,
        },
        options: _verificationOptions(
          captchaToken: captchaToken,
          appCheckToken: appCheckToken,
        ),
      );
      final data = res.data;
      if (data is! Map) {
        throw const ApiException(message: 'Unexpected sign-up response.');
      }
      final body = Map<String, dynamic>.from(data);
      final headerToken = _extractBearerToken(res);
      final parsed = AuthSession.fromJson(body);
      final token =
          parsed.sessionToken.isNotEmpty ? parsed.sessionToken : headerToken;
      if (token.isEmpty) {
        return SignUpResult(user: parsed.user);
      }
      final session = parsed.sessionToken.isNotEmpty
          ? parsed
          : AuthSession(
              user: parsed.user,
              sessionToken: token,
              activeOrganizationId: parsed.activeOrganizationId,
              organization: parsed.organization,
              expiresAt: parsed.expiresAt,
              fcm: parsed.fcm,
              notify: parsed.notify,
            );
      return SignUpResult(user: session.user, session: session);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  /// POST /api/auth/update-session
  ///
  /// Updates **only** the current session's additional fields. Only the values
  /// actually supplied are sent, so `updateSession(notify: false)` produces
  /// `{"notify": false}` and never touches `fcm` (or the user record).
  Future<AuthSession> updateSession({String? fcm, bool? notify}) async {
    return _authRequest(
      () => _dio.post<dynamic>(
        '/api/auth/update-session',
        data: {
          'fcm': ?fcm,
          'notify': ?notify,
        },
      ),
    );
  }

  /// POST /api/notifications/devices — register/rotate this device's FID.
  ///
  /// Legacy registration tokens remain accepted while clients migrate.
  Future<void> registerPushDevice({
    String? fid,
    String? token,
    bool enabled = true,
    String platform = 'unknown',
    String appId = 'musician',
  }) async {
    if ((fid == null) == (token == null)) {
      throw ArgumentError('Provide exactly one of fid or token.');
    }
    await _guard(
      () => _dio.post<dynamic>(
        '/api/notifications/devices',
        data: {
          if (fid != null) 'fid': fid,
          if (token != null) 'token': token,
          'enabled': enabled,
          'platform': platform,
          'appId': appId,
        },
      ),
    );
  }

  /// DELETE /api/notifications/devices — disable a device target for this user.
  Future<void> disablePushDevice({String? fid, String? token}) async {
    if ((fid == null) == (token == null)) {
      throw ArgumentError('Provide exactly one of fid or token.');
    }
    await _guard(
      () => _dio.delete<dynamic>(
        '/api/notifications/devices',
        data: {
          if (fid != null) 'fid': fid,
          'token': ?token,
          'enabled': false,
        },
      ),
    );
  }

  /// Signs in (or signs up) with a native provider credential.
  ///
  /// POSTs Better Auth's `/api/auth/sign-in/social` with the provider id and
  /// the credential the native provider produced (the `signIn.social({idToken})`
  /// shape). When an ID token is sent, Better Auth skips the OAuth redirect:
  /// it verifies the token itself, then finds or creates the user, so the
  /// response is the same `{user, token}` payload as email sign-in and is
  /// stored through the exact same session path. The server decides whether
  /// this is a sign-in or a sign-up; no captcha is involved on this endpoint.
  Future<AuthSession> signInWithSocial({
    required String providerId,
    required SocialAuthCredential credential,
  }) async {
    return _requireToken(
      await _authRequest(
        () => _dio.post<dynamic>(
          '/api/auth/sign-in/social',
          data: {'provider': providerId, 'idToken': credential.toJson()},
        ),
      ),
    );
  }

  Future<void> signOut() async {
    try {
      await _dio.post<dynamic>('/api/auth/sign-out');
    } on DioException {
      // Sign-out is best-effort; a failed call still clears local state.
    } finally {
      await _cookieJar?.deleteAll();
    }
  }

  // ── Verification & password reset ────────────────────────────────────────

  Future<void> requestPasswordReset({
    required String email,
    String? captchaToken,
    String? appCheckToken,
  }) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/request-password-reset',
        data: {'email': email},
        options: _verificationOptions(
          captchaToken: captchaToken,
          appCheckToken: appCheckToken,
        ),
      ),
    );
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/reset-password',
        data: {'newPassword': newPassword, 'token': token},
      ),
    );
  }

  Future<void> sendVerificationEmail({String? email}) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/send-verification-email',
        data: {'email': ?email},
      ),
    );
  }

  // ── Account management ───────────────────────────────────────────────────

  Future<AuthSession> updateUser({String? name, String? image}) async {
    return _authRequest(
      () => _dio.post<dynamic>(
        '/api/auth/update-user',
        data: {
          'name': ?name,
          'image': ?image,
        },
      ),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'revokeOtherSessions': true,
        },
      ),
    );
  }

  Future<void> changeEmail({required String newEmail}) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/change-email',
        data: {'newEmail': newEmail},
      ),
    );
  }

  // ── Organization plugin ──────────────────────────────────────────────────

  /// The active (full) organization, or `null` when none is set.
  ///
  /// Also caches the raw `members` list on the response so
  /// [resolveMemberRole] can avoid an extra round-trip when callers pass it.
  Future<Organization?> getFullOrganization() async {
    try {
      final res =
          await _dio.get<dynamic>('/api/auth/organization/get-full-organization');
      final data = res.data;
      if (data == null) return null;
      final map = _asMap(data);
      if (map.isEmpty) return null;
      _lastFullOrganizationMembers = map['members'];
      return Organization.fromJson(map);
    } on DioException {
      _lastFullOrganizationMembers = null;
      return null;
    }
  }

  /// Members array from the most recent [getFullOrganization] call, if any.
  Object? _lastFullOrganizationMembers;

  /// Active membership role for [userId] in the current organization.
  ///
  /// Prefers the members list from the last full-org fetch (same as Studio),
  /// then falls back to `GET /organization/get-active-member-role`.
  Future<String?> resolveMemberRole({required String userId}) async {
    final fromMembers = _roleFromMembers(
      _lastFullOrganizationMembers,
      userId,
    );
    if (fromMembers != null) return fromMembers;
    return getActiveMemberRole();
  }

  /// `GET /api/auth/organization/get-active-member-role` → `{ role }`.
  Future<String?> getActiveMemberRole() async {
    try {
      final res = await _dio.get<dynamic>(
        '/api/auth/organization/get-active-member-role',
      );
      final map = _asMap(res.data);
      final role = map['role'];
      return role is String && role.isNotEmpty ? role : null;
    } on DioException {
      return null;
    }
  }

  static String? _roleFromMembers(Object? members, String userId) {
    if (members is! List) return null;
    for (final raw in members) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      if (map['userId'] != userId) continue;
      final role = map['role'];
      if (role is String && role.isNotEmpty) return role;
    }
    return null;
  }

  Future<List<Organization>> listOrganizations() async {
    final res = await _dio.get<dynamic>('/api/auth/organization/list');
    final data = res.data;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Organization.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> setActiveOrganization(String slug) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/organization/set-active',
        data: {'organizationSlug': slug},
      ),
    );
  }

  /// Whether the active organization has an entitled subscription or trial.
  Future<bool> fetchSubscriptionEntitlement() async {
    try {
      final res = await _dio.get<dynamic>('/api/billing/entitlement');
      final data = res.data;
      if (data is Map && data['entitled'] == true) return true;
      return false;
    } on DioException {
      // Fail open for network blips — the UI warning is advisory.
      return true;
    }
  }

  /// Pending invitations addressed to the signed-in user.
  Future<List<OrganizationInvitation>> listUserInvitations() async {
    try {
      final res = await _dio.get<dynamic>(
        '/api/auth/organization/list-user-invitations',
      );
      final data = res.data;
      final List<dynamic>? rawList;
      if (data is List) {
        rawList = data;
      } else if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        final nested = map['invitations'] ?? map['data'];
        rawList = nested is List ? nested : null;
      } else {
        rawList = null;
      }
      if (rawList == null) return const [];
      return rawList
          .whereType<Map>()
          .map((e) => OrganizationInvitation.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Future<void> acceptInvitation(String invitationId) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/organization/accept-invitation',
        data: {'invitationId': invitationId},
      ),
    );
  }

  Future<void> rejectInvitation(String invitationId) async {
    await _guard(
      () => _dio.post<dynamic>(
        '/api/auth/organization/reject-invitation',
        data: {'invitationId': invitationId},
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Options _verificationOptions({String? captchaToken, String? appCheckToken}) =>
      Options(extra: {
        if (captchaToken != null && captchaToken.isNotEmpty)
          kCaptchaTokenExtraKey: captchaToken,
        if (appCheckToken != null && appCheckToken.isNotEmpty)
          kAppCheckTokenExtraKey: appCheckToken,
      });

  Future<AuthSession> _authRequest(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final res = await request();
      final token = _extractBearerToken(res);
      final data = res.data;
      if (data is Map) {
        final body = Map<String, dynamic>.from(data);
        if (body['twoFactorRedirect'] == true) {
          final rawMethods = body['twoFactorMethods'];
          final methods = rawMethods is List
              ? rawMethods
                    .map(_twoFactorMethod)
                    .whereType<TwoFactorMethod>()
                    .toList()
              : const <TwoFactorMethod>[];
          throw TwoFactorRequiredException(
            methods.isEmpty ? TwoFactorMethod.values : methods,
          );
        }
        final session = AuthSession.fromJson(body);
        if (token.isNotEmpty && session.sessionToken.isEmpty) {
          // Prefer the bearer header token when the body omitted it.
          return AuthSession(
            user: session.user,
            sessionToken: token,
            activeOrganizationId: session.activeOrganizationId,
            organization: session.organization,
            expiresAt: session.expiresAt,
            fcm: session.fcm,
            notify: session.notify,
          );
        }
        return session;
      }
      return AuthSession(
        user: const AuthUser(id: '', name: '', email: ''),
        sessionToken: token,
      );
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  AuthSession _requireToken(AuthSession session) {
    if (session.sessionToken.isEmpty) {
      throw const ApiException(
        message: 'Authentication succeeded without a session token.',
      );
    }
    return session;
  }

  String _extractBearerToken(Response<dynamic> res) {
    final header = res.headers.value('set-auth-token');
    return header ?? '';
  }

  TwoFactorMethod? _twoFactorMethod(Object? value) => switch (value) {
    'totp' => TwoFactorMethod.totp,
    'otp' => TwoFactorMethod.otp,
    'backup' || 'backupCode' => TwoFactorMethod.backup,
    _ => null,
  };

  Future<void> _guard(Future<Response<dynamic>> Function() request) async {
    try {
      await request();
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }
}
