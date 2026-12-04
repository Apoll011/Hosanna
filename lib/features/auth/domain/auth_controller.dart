import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/auth/app_check_service.dart';
import '../../../core/auth/auth_session.dart';
import '../../../core/auth/captcha_required_exception.dart';
import '../../../core/auth/session_store.dart';
import '../../../core/auth/social_auth_exception.dart';
import '../../../core/auth/two_factor_required_exception.dart';
import '../../../core/auth/social_auth_provider.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../notifications/data/fcm_service.dart';
import '../../notifications/data/notification_consent_store.dart';
import '../data/auth_repository.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.organization,
    this.memberRole,
    this.resolvingOrganization = false,
    this.hasActiveSubscription = true,
  });

  final AuthStatus status;
  final AuthSession? session;
  final Organization? organization;

  /// Better Auth org membership role for the signed-in user in [organization]
  /// (e.g. `owner`, `admin`, `musician`, `guest`). Used for local RBAC gates.
  final String? memberRole;

  /// True while the active organization is being fetched after sign-in/sign-up
  /// (or when re-resolving it), so the router can show a loading screen instead
  /// of briefly flashing the "join an org" onboarding page.
  final bool resolvingOrganization;

  /// False when the active org has no entitled subscription/trial (read-only).
  final bool hasActiveSubscription;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    Organization? organization,
    String? memberRole,
    bool? resolvingOrganization,
    bool? hasActiveSubscription,
    bool clearSession = false,
    bool clearMemberRole = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      organization: clearSession ? null : (organization ?? this.organization),
      memberRole: clearSession || clearMemberRole
          ? null
          : (memberRole ?? this.memberRole),
      resolvingOrganization:
          resolvingOrganization ?? this.resolvingOrganization,
      hasActiveSubscription:
          hasActiveSubscription ?? this.hasActiveSubscription,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(
    this._repository,
    this._store,
    this._tokenStore,
    this._config, {
    FcmService? fcm,
    NotificationConsentStore? consentStore,
    AppCheckService? appCheck,
  }) : _fcm = fcm ?? FcmService(),
       _consent = consentStore ?? InMemoryNotificationConsentStore(),
       _appCheck = appCheck ?? AppCheckService(),
       super(const AuthState(status: AuthStatus.loading)) {
    _fcmSubscription = _fcm.onRegistered.listen(_onFidRegistered);
  }

  final AuthRepository _repository;
  final SessionStore _store;
  final TokenStore _tokenStore;
  final AppConfig _config;
  final FcmService _fcm;
  final NotificationConsentStore _consent;
  final AppCheckService _appCheck;

  StreamSubscription<String>? _fcmSubscription;
  String? _currentFid;
  String? _syncedFidSessionKey;
  String? _pendingFidSessionKey;
  Future<void>? _pendingFidSync;

  /// Bumped on every [switchOrganization] so a slow resolve from switch A
  /// cannot overwrite state after the user already moved to org B.
  int _orgSwitchEpoch = 0;

  /// Restores a persisted session on launch, then verifies it against the
  /// server (falling back to the cached session on network errors).
  Future<void> checkSession() async {
    final cached = await _store.readSession();
    final cachedToken = await _store.readToken();
    final cachedRole = await _store.readMemberRole();
    final effectiveCachedToken = (cachedToken != null && cachedToken.isNotEmpty)
        ? cachedToken
        : (cached?.sessionToken ?? '');
    final hasValidCache =
        cached != null && !cached.isExpired && effectiveCachedToken.isNotEmpty;

    if (hasValidCache) {
      _tokenStore.update(effectiveCachedToken);
      // Restore RBAC offline: song edit/create gates use [memberRole], and
      // song writes already persist locally as dirty until sync resumes.
      final roleForOrg =
          cachedRole != null && cachedRole.orgId == cached.organization?.id
          ? cachedRole.role
          : null;
      state = AuthState(
        status: AuthStatus.authenticated,
        session: cached,
        organization: cached.organization,
        memberRole: roleForOrg,
      );
    }

    try {
      final fresh = await _repository.getSession();
      if (fresh == null) {
        await _clearSession();
        return;
      }
      final resolvedToken = fresh.sessionToken.isNotEmpty
          ? fresh.sessionToken
          : effectiveCachedToken;
      if (resolvedToken.isEmpty) {
        await _clearSession();
        return;
      }
      await _applySession(fresh, token: resolvedToken);
      await _resolveOrganization(fresh);
      await syncFid();
    } on ApiException catch (e) {
      // Explicit auth rejection -> sign out; network error -> keep valid cache.
      if (_isAuthRejection(e)) {
        await _clearSession();
      } else if (hasValidCache) {
        // Keep the cached (offline) session + role.
      } else {
        await _clearSession();
      }
    } catch (_) {
      if (!hasValidCache) await _clearSession();
    }
  }

  /// Re-fetches the current session from the server (for example, to pick up
  /// `emailVerified` changes after the user clicks a verification link).
  Future<void> refreshSession() async {
    final fresh = await _repository.getSession();
    if (fresh == null) {
      await _clearSession();
      return;
    }
    final fallbackToken =
        _tokenStore.token ?? state.session?.sessionToken ?? '';
    final resolvedToken = fresh.sessionToken.isNotEmpty
        ? fresh.sessionToken
        : fallbackToken;
    if (resolvedToken.isEmpty) {
      await _clearSession();
      return;
    }
    await _applySession(fresh, token: resolvedToken);
    await _resolveOrganization(fresh);
  }

  Future<void> signIn({
    required String email,
    required String password,
    String? captchaToken,
    String? appCheckToken,
    Future<String?> Function()? requestCaptcha,
  }) async {
    final resolvedAppCheck = appCheckToken ?? await _appCheck.getToken();
    _requireVerificationIfNeeded(
      captchaToken: captchaToken,
      appCheckToken: resolvedAppCheck,
    );
    unawaited(
      AnalyticsService.instance.track(const SignInStarted(method: 'email')),
    );
    final consented = await _consent.read();
    final session = await _signInWithCaptchaRetry(
      email: email.trim(),
      password: password,
      captchaToken: captchaToken,
      appCheckToken: resolvedAppCheck,
      requestCaptcha: requestCaptcha,
      // No explicit consent yet → the session starts with notifications off.
      notify: consented == true,
    );
    await _applySession(session, token: session.sessionToken);
    await _resolveOrganization(session);
    await _applyNotificationConsent();
    await syncFid();
    unawaited(
      AnalyticsService.instance.track(
        SignInSucceeded(method: 'email', userId: session.user.id),
      ),
    );
    unawaited(
      AnalyticsService.instance.identify(
        session.user.id,
        email: session.user.email,
        name: session.user.name,
      ),
    );
  }

  Future<void> verifyTwoFactor({
    required TwoFactorMethod method,
    required String code,
  }) async {
    final session = await _repository.verifyTwoFactor(
      method: method,
      code: code,
    );
    await _applySession(session, token: session.sessionToken);
    await _resolveOrganization(session);
    await _applyNotificationConsent();
    await syncFid();
    unawaited(
      AnalyticsService.instance.track(
        SignInSucceeded(method: 'email', userId: session.user.id),
      ),
    );
    unawaited(
      AnalyticsService.instance.identify(
        session.user.id,
        email: session.user.email,
        name: session.user.name,
      ),
    );
  }

  Future<void> sendTwoFactorOtp() => _repository.sendTwoFactorOtp();

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String? captchaToken,
    String? appCheckToken,
    String termsAcceptedVersion = kCurrentTermsVersion,
    Future<String?> Function()? requestSignInCaptcha,
  }) async {
    final resolvedAppCheck = appCheckToken ?? await _appCheck.getToken();
    _requireVerificationIfNeeded(
      captchaToken: captchaToken,
      appCheckToken: resolvedAppCheck,
    );
    unawaited(
      AnalyticsService.instance.track(const SignUpStarted(method: 'email')),
    );
    final consented = await _consent.read();
    final trimmedEmail = email.trim();
    final result = await _repository.signUp(
      name: name.trim(),
      email: trimmedEmail,
      password: password,
      captchaToken: captchaToken,
      appCheckToken: resolvedAppCheck,
      // No explicit consent yet -> the session starts with notifications off.
      notify: consented == true,
      termsAcceptedVersion: termsAcceptedVersion,
    );
    unawaited(
      AnalyticsService.instance.track(
        SignUpSucceeded(method: 'email', userId: result.user.id),
      ),
    );

    final AuthSession session;
    if (result.session != null && result.session!.sessionToken.isNotEmpty) {
      session = result.session!;
    } else {
      // Better Auth is configured with `autoSignIn: false`, so sign-up creates
      // the user without returning a session token. On mobile, reuse/refresh
      // the App Check token; otherwise obtain a fresh single-use Turnstile token.
      final signInAppCheck =
          (resolvedAppCheck != null && resolvedAppCheck.isNotEmpty)
          ? (await _appCheck.getToken() ?? resolvedAppCheck)
          : null;
      final signInCaptcha =
          (signInAppCheck == null && _config.isTurnstileConfigured)
          ? await requestSignInCaptcha?.call()
          : null;
      _requireVerificationIfNeeded(
        captchaToken: signInCaptcha,
        appCheckToken: signInAppCheck,
      );
      session = await _signInWithCaptchaRetry(
        email: trimmedEmail,
        password: password,
        captchaToken: signInCaptcha,
        appCheckToken: signInAppCheck,
        requestCaptcha: requestSignInCaptcha,
        notify: consented == true,
      );
      unawaited(
        AnalyticsService.instance.track(
          SignInSucceeded(method: 'email', userId: session.user.id),
        ),
      );
    }

    await _applySession(session, token: session.sessionToken);
    await _resolveOrganization(session);
    await _applyNotificationConsent();
    await syncFid();
    unawaited(
      AnalyticsService.instance.identify(
        session.user.id,
        email: session.user.email,
        name: session.user.name,
      ),
    );
  }

  Future<AuthSession> _signInWithCaptchaRetry({
    required String email,
    required String password,
    required String? captchaToken,
    required String? appCheckToken,
    required Future<String?> Function()? requestCaptcha,
    required bool notify,
  }) async {
    try {
      return await _repository.signIn(
        email: email,
        password: password,
        captchaToken: captchaToken,
        appCheckToken: appCheckToken,
        notify: notify,
      );
    } on ApiException catch (error) {
      if (error.code != 'VERIFICATION_FAILED' ||
          captchaToken == null ||
          requestCaptcha == null) {
        rethrow;
      }
      final freshCaptcha = await requestCaptcha();
      _requireVerificationIfNeeded(
        captchaToken: freshCaptcha,
        appCheckToken: appCheckToken,
      );
      return _repository.signIn(
        email: email,
        password: password,
        captchaToken: freshCaptcha,
        appCheckToken: appCheckToken,
        notify: notify,
      );
    }
  }

  /// Signs in — or signs up — with a native social provider.
  ///
  /// Both auth screens call this same method: the provider only supplies a
  /// credential, and Better Auth decides whether it belongs to an existing
  /// account or a new one. No captcha is required on the social endpoint, and
  /// the resulting session is applied through the same path as email sign-in.
  Future<void> signInWithSocial(SocialAuthProvider provider) async {
    final credential = await provider.authenticate();
    unawaited(
      AnalyticsService.instance.track(SignInStarted(method: provider.id)),
    );
    try {
      final session = await _repository.signInWithSocial(
        providerId: provider.id,
        credential: credential,
      );
      await _applySession(session, token: session.sessionToken);
      await _resolveOrganization(session);
      // Same per-device sync as email auth: the social flow creates a session
      // on this device too.
      await _applyNotificationConsent();
      await syncFid();
      unawaited(
        AnalyticsService.instance.track(
          SignInSucceeded(method: provider.id, userId: session.user.id),
        ),
      );
      unawaited(
        AnalyticsService.instance.identify(
          session.user.id,
          email: session.user.email,
          name: session.user.name,
        ),
      );
    } on ApiException catch (e) {
      unawaited(
        AnalyticsService.instance.track(
          SignInFailed(method: provider.id, error: e.message),
        ),
      );
      throw _socialFailure(e);
    }
  }

  Future<void> signOut() async {
    // Track before resetting so the event is still attributed to the user.
    await AnalyticsService.instance.track(const SignOutRequested());
    // Disable the PushDevice before revoking the session so the server does
    // not keep delivering to a token that no longer belongs to an active login.
    final fid = _currentFid;
    final legacyToken = state.session?.fcm;
    if (fid != null && fid.isNotEmpty) {
      try {
        await _repository.disablePushDevice(fid: fid);
      } catch (_) {
        // Best-effort — session revoke hooks also detach devices by sessionId.
      }
    } else if (legacyToken != null && legacyToken.isNotEmpty) {
      try {
        await _repository.disablePushDevice(token: legacyToken);
      } catch (_) {
        // Best-effort — session revoke hooks also detach devices by sessionId.
      }
    }
    try {
      await _repository.signOut();
    } finally {
      await AnalyticsService.instance.reset();
      await _clearSession();
    }
  }

  // ── FCM / per-session notifications ──────────────────────────────────────

  /// Registers this device's Firebase Installation ID with the PushDevice
  /// registry. Does nothing when signed out.
  Future<void> syncFid() async {
    final session = state.session;
    if (session == null) return;
    final fid = await _fcm.register();
    if (fid == null || fid.isEmpty) return;
    _currentFid = fid;
    await _syncRegisteredFid(fid);
  }

  /// Enables/disables server notifications for **this** device.
  /// Updates PushDevice.enabled and session.notify together.
  Future<void> setNotify(bool value) async {
    final fid = await _fcm.register() ?? _currentFid;
    final legacyToken = fid == null ? state.session?.fcm : null;
    if (fid != null && fid.isNotEmpty) {
      try {
        if (value) {
          await _repository.registerPushDevice(fid: fid, enabled: true);
        } else {
          await _repository.disablePushDevice(fid: fid);
        }
      } catch (_) {
        // Fall through to session update.
      }
    } else if (legacyToken != null && legacyToken.isNotEmpty) {
      try {
        if (value) {
          await _repository.registerPushDevice(
            token: legacyToken,
            enabled: true,
          );
        } else {
          await _repository.disablePushDevice(token: legacyToken);
        }
      } catch (_) {
        // Fall through to session update.
      }
    }
    await updateCurrentSession(notify: value, fcm: legacyToken);
  }

  /// Records the user's consent decision for this device.
  Future<void> recordNotificationConsent(bool consented) =>
      _consent.write(consented);

  /// Ensures a session without explicit consent has `notify` disabled.
  ///
  /// Email sign-in/sign-up already send this at creation time; this also
  /// covers the social flow (whose endpoint has no `notify` field) and any
  /// server that does not echo the additional field back.
  Future<void> _applyNotificationConsent() async {
    final consented = await _consent.read();
    final session = state.session;
    if (session == null) return;
    if (consented != true && session.notify) {
      try {
        await updateCurrentSession(notify: false);
      } catch (_) {
        // Best-effort; retried on the next auth/startup.
      }
    }
  }

  /// Updates the current session's additional fields via
  /// `POST /api/auth/update-session`, then mirrors the change locally.
  ///
  /// Only the supplied values are sent, and only the current session is
  /// touched — other devices/sessions keep their own `fcm`/`notify`.
  Future<void> updateCurrentSession({String? fcm, bool? notify}) async {
    final current = state.session;
    if (current == null) return;
    await _repository.updateSession(fcm: fcm, notify: notify);
    // Mirror exactly what we asked for; `copyWithFcm` keeps whatever was not
    // supplied (e.g. `notify: false` leaves `fcm` intact).
    final merged = current.copyWithFcm(fcm: fcm, notify: notify);
    _tokenStore.update(merged.sessionToken);
    await _store.writeSession(merged);
    state = state.copyWith(session: merged);
  }

  @override
  void dispose() {
    _fcmSubscription?.cancel();
    super.dispose();
  }

  Future<void> _onFidRegistered(String fid) {
    _currentFid = fid;
    return _syncRegisteredFid(fid);
  }

  Future<void> _syncRegisteredFid(String fid) {
    final session = state.session;
    if (session == null || fid.isEmpty) return Future<void>.value();
    final sessionKey = '${session.sessionToken}:$fid';
    if (_syncedFidSessionKey == sessionKey) return Future<void>.value();
    if (_pendingFidSessionKey == sessionKey && _pendingFidSync != null) {
      return _pendingFidSync!;
    }

    final sync = _registerFidForSession(fid, sessionKey);
    _pendingFidSessionKey = sessionKey;
    _pendingFidSync = sync;
    return sync.whenComplete(() {
      if (_pendingFidSessionKey == sessionKey) {
        _pendingFidSessionKey = null;
        _pendingFidSync = null;
      }
    });
  }

  Future<void> _registerFidForSession(String fid, String sessionKey) async {
    try {
      final consented = await _consent.read();
      await _repository.registerPushDevice(
        fid: fid,
        enabled: consented == true,
      );
      _syncedFidSessionKey = sessionKey;
    } catch (error) {
      debugPrint('AuthController: FID sync failed: $error');
    }
  }

  Future<void> updateProfile({String? name}) async {
    final session = await _repository.updateUser(name: name);
    final current = state.session;
    final merged = AuthSession(
      user: session.user,
      sessionToken: current?.sessionToken ?? session.sessionToken,
      activeOrganizationId:
          current?.activeOrganizationId ?? session.activeOrganizationId,
      organization: current?.organization ?? session.organization,
      expiresAt: current?.expiresAt ?? session.expiresAt,
      fcm: current?.fcm ?? session.fcm,
      notify: current?.notify ?? session.notify,
    );
    await _applySession(merged, token: merged.sessionToken);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _repository.changePassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );

  Future<void> changeEmail({required String newEmail}) =>
      _repository.changeEmail(newEmail: newEmail);

  Future<void> requestPasswordReset({
    required String email,
    String? captchaToken,
    String? appCheckToken,
  }) async {
    final resolvedAppCheck = appCheckToken ?? await _appCheck.getToken();
    _requireVerificationIfNeeded(
      captchaToken: captchaToken,
      appCheckToken: resolvedAppCheck,
    );
    await _repository.requestPasswordReset(
      email: email.trim(),
      captchaToken: captchaToken,
      appCheckToken: resolvedAppCheck,
    );
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) => _repository.resetPassword(token: token, newPassword: newPassword);

  Future<void> sendVerificationEmail() =>
      _repository.sendVerificationEmail(email: state.session?.user.email);

  Future<List<OrganizationInvitation>> listInvitations() =>
      _repository.listUserInvitations();

  Future<void> acceptInvitation(String invitationId) async {
    await _repository.acceptInvitation(invitationId);
    // The server sets the accepted org as active; re-resolve it locally so the
    // app routes into the org and triggers the initial sync.
    final session = state.session;
    if (session != null) {
      await _resolveOrganization(session);
    }
  }

  Future<void> rejectInvitation(String invitationId) =>
      _repository.rejectInvitation(invitationId);

  /// Organizations the user belongs to (for the workspace switcher).
  Future<List<Organization>> listOrganizations() =>
      _repository.listOrganizations();

  /// Switches the active organization and re-resolves it locally.
  ///
  /// Rapid successive calls are serialized by [_orgSwitchEpoch]: only the
  /// latest switch applies [AuthState.organization] / member role.
  Future<void> switchOrganization(String slug) async {
    final epoch = ++_orgSwitchEpoch;
    state = state.copyWith(resolvingOrganization: true);
    await _repository.setActiveOrganization(slug);
    if (epoch != _orgSwitchEpoch) return;
    final session = state.session;
    if (session == null) {
      state = state.copyWith(resolvingOrganization: false);
      return;
    }
    await _resolveOrganization(session, switchEpoch: epoch);
  }

  Future<void> _refreshEntitlement() async {
    try {
      final entitled = await _repository.fetchSubscriptionEntitlement();
      state = state.copyWith(hasActiveSubscription: entitled);
    } catch (_) {
      // Non-fatal — keep previous entitlement flag.
    }
  }

  // ── Internals ────────────────────────────────────────────────────────────

  void _requireVerificationIfNeeded({
    String? captchaToken,
    String? appCheckToken,
  }) {
    if (appCheckToken != null && appCheckToken.isNotEmpty) return;
    _requireCaptchaIfNeeded(captchaToken);
  }

  void _requireCaptchaIfNeeded(String? captchaToken) {
    if (_config.isTurnstileConfigured &&
        (captchaToken == null || captchaToken.isEmpty)) {
      throw const CaptchaRequiredException(cancelled: true);
    }
  }

  Future<void> _applySession(
    AuthSession session, {
    required String token,
  }) async {
    final merged = token.isEmpty
        ? session
        : AuthSession(
            user: session.user,
            sessionToken: token,
            activeOrganizationId: session.activeOrganizationId,
            organization: session.organization,
            expiresAt: session.expiresAt,
            fcm: session.fcm,
            notify: session.notify,
          );
    if (merged.sessionToken.isEmpty) {
      throw const ApiException(
        message: 'Authentication succeeded without a session token.',
      );
    }
    _tokenStore.update(merged.sessionToken);
    await _store.writeToken(merged.sessionToken);
    await _store.writeSession(merged);
    final org = merged.organization ?? state.organization;
    final sameOrg = org?.id != null && org!.id == state.organization?.id;
    state = AuthState(
      status: AuthStatus.authenticated,
      session: merged,
      organization: org,
      // Keep the last known role until `_resolveOrganization` refreshes it so
      // a mid-session network blip does not hide edit actions.
      memberRole: sameOrg ? state.memberRole : null,
      // If we don't know the org yet, the router shows a loading screen until
      // `_resolveOrganization` finishes instead of flashing onboarding.
      resolvingOrganization: org == null,
    );
  }

  Future<void> _resolveOrganization(
    AuthSession session, {
    int? switchEpoch,
  }) async {
    bool isStale() => switchEpoch != null && switchEpoch != _orgSwitchEpoch;

    try {
      var org = await _repository.getFullOrganization();
      if (isStale()) return;
      if (org == null) {
        final orgs = await _repository.listOrganizations();
        if (isStale()) return;
        if (orgs.isNotEmpty) {
          await _repository.setActiveOrganization(orgs.first.slug);
          if (isStale()) return;
          org = await _repository.getFullOrganization();
          if (isStale()) return;
        }
      }
      if (org != null) {
        final merged = AuthSession(
          user: session.user,
          sessionToken: session.sessionToken,
          activeOrganizationId: org.id,
          organization: org,
          expiresAt: session.expiresAt,
          fcm: session.fcm,
          notify: session.notify,
        );
        final role = await _repository.resolveMemberRole(
          userId: session.user.id,
        );
        if (isStale()) return;
        await _store.writeSession(merged);
        if (role != null && role.isNotEmpty) {
          await _store.writeMemberRole(orgId: org.id, role: role);
        } else {
          await _store.clearMemberRole();
        }
        if (isStale()) return;
        state = state.copyWith(
          session: merged,
          organization: org,
          memberRole: role,
          resolvingOrganization: false,
          clearMemberRole: role == null || role.isEmpty,
        );
        await _refreshEntitlement();
      } else {
        if (isStale()) return;
        await _store.clearMemberRole();
        state = state.copyWith(
          resolvingOrganization: false,
          clearMemberRole: true,
        );
      }
    } catch (_) {
      if (isStale()) return;
      // Non-fatal: sync will surface any missing active-org as a 403.
      // Keep any previously cached memberRole so offline editing stays available.
      state = state.copyWith(resolvingOrganization: false);
    }
  }

  Future<void> _clearSession() async {
    _syncedFidSessionKey = null;
    _pendingFidSessionKey = null;
    _pendingFidSync = null;
    _tokenStore.update(null);
    await _store.clear();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  bool _isAuthRejection(ApiException e) {
    final s = e.statusCode;
    return s == 401 || s == 403 || s == 404;
  }

  /// Folds a Better Auth failure into the social error model so the UI only
  /// has to understand [SocialAuthException].
  SocialAuthException _socialFailure(ApiException e) {
    if (e.isNetworkError) {
      return SocialAuthException(
        SocialAuthErrorCode.network,
        message: e.message,
        cause: e,
      );
    }
    final status = e.statusCode;
    if (status == 401 ||
        status == 403 ||
        e.code == 'INVALID_TOKEN' ||
        e.code == 'OAUTH_LINK_ERROR') {
      return SocialAuthException(
        SocialAuthErrorCode.rejected,
        message: e.message,
        cause: e,
      );
    }
    if (status != null && status >= 500) {
      return SocialAuthException(
        SocialAuthErrorCode.server,
        message: e.message,
        cause: e,
      );
    }
    return SocialAuthException(
      SocialAuthErrorCode.unknown,
      message: e.message,
      cause: e,
    );
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(
      ref.watch(authRepositoryProvider),
      ref.watch(sessionStoreProvider),
      ref.watch(tokenStoreProvider),
      ref.watch(appConfigProvider),
      fcm: ref.watch(fcmServiceProvider),
      consentStore: ref.watch(notificationConsentStoreProvider),
      appCheck: ref.watch(appCheckServiceProvider),
    );
  },
);

/// Convenience provider exposing just the current session (null when signed out).
final authSessionProvider = Provider<AuthSession?>((ref) {
  return ref.watch(authControllerProvider).session;
});
