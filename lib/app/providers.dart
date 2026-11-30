import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hosanna/features/services/data/service_annotation_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/analytics/analytics.dart';
import '../core/auth/app_check_service.dart';
import '../core/auth/session_store.dart';
import '../core/auth/social_auth_provider.dart';
import '../core/config/app_config.dart';
import '../core/db/database.dart';
import '../core/network/api_client.dart';
import '../core/network/hosanna_api.dart';
import '../core/network/sentinel_client.dart';
import '../core/network/user_agent.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/google_auth_provider.dart';
import '../features/notifications/data/fcm_service.dart';
import '../features/notifications/data/notification_consent_store.dart';

/// Compile-time configuration (API URL, hosted Turnstile page URL).
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.instance);

/// Singleton analytics service — exposes [AnalyticsService.instance] via
/// Riverpod so widgets can depend on it without importing the service directly.
final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService.instance,
);

/// In-memory bearer token read by the Dio auth interceptor.
final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

/// Secure storage for the session + bearer token.
final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

/// On-device Drift database. Overridden in `main()` with the opened instance.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// Cookie jar for Better Auth's session cookie. Overridden in `main()`.
final cookieJarProvider = Provider<CookieJar>(
  (ref) => throw UnimplementedError('cookieJarProvider must be overridden'),
);

/// Shared preferences for small key-value state (sync checkpoints, timestamps).
/// Overridden in `main()`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// Shared Dio instance (cookies + bearer + captcha + user-agent + error
/// normalization). A stable random install id is generated once, persisted in
/// [sharedPreferencesProvider], and baked into the User-Agent so server logs
/// can tell installs apart.
final dioProvider = Provider<Dio>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  var installId = prefs.getString(kInstallIdPrefsKey);
  if (installId == null || installId.isEmpty) {
    installId = generateInstallId();
    // Fire-and-forget: the id only needs to survive restarts; a lost write
    // just means the next launch mints a new one.
    unawaited(prefs.setString(kInstallIdPrefsKey, installId));
  }
  var sentinelVisitorId = prefs.getString(kSentinelVisitorIdPrefsKey);
  if (sentinelVisitorId == null || sentinelVisitorId.isEmpty) {
    sentinelVisitorId = generateSentinelVisitorId();
    unawaited(prefs.setString(kSentinelVisitorIdPrefsKey, sentinelVisitorId));
  }
  return buildDio(
    config: ref.watch(appConfigProvider),
    tokenStore: ref.watch(tokenStoreProvider),
    cookieJar: ref.watch(cookieJarProvider),
    installId: installId,
    sentinelVisitorId: sentinelVisitorId,
  );
});

/// Typed OpenAPI client for `/api` REST (replication, notes, annotations, …).
/// Auth (`/api/auth/*`) uses [dioProvider] (auth host) via [AuthRepository].
final hosannaApiProvider = Provider<HosannaApi>((ref) {
  return HosannaApi.fromSharedDio(
    ref.watch(dioProvider),
    config: ref.watch(appConfigProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(dioProvider),
    cookieJar: ref.watch(cookieJarProvider),
  );
});

/// Firebase Cloud Messaging wrapper. `main()` overrides this with an instance
/// marked available once `Firebase.initializeApp` succeeds; the default (and
/// the test default) is an unconfigured service whose calls are safe no-ops.
final fcmServiceProvider = Provider<FcmService>((ref) => FcmService());

/// Firebase App Check wrapper. `main()` overrides this once `FirebaseAppCheck`
/// is activated; the default (and test default) is a safe no-op.
final appCheckServiceProvider =
    Provider<AppCheckService>((ref) => AppCheckService());

/// Per-device notification consent (drives `session.notify`).
final notificationConsentStoreProvider = Provider<NotificationConsentStore>(
  (ref) => PrefsNotificationConsentStore(ref.watch(sharedPreferencesProvider)),
);

/// Native social sign-in providers offered by this build.
///
/// The auth screens iterate this list and depend only on [SocialAuthProvider],
/// so registering Apple/GitHub/Microsoft later is a one-line change here. A
/// provider is kept in the list even when its configuration is missing, so the
/// app reports a clear configuration error instead of silently hiding the
/// button.
final socialAuthProvidersProvider = Provider<List<SocialAuthProvider>>((ref) {
  return [
    GoogleAuthProvider(ref.watch(appConfigProvider)),
  ];
});

/// Key of the shell's [Scaffold], letting branch pages open the navigation
/// drawer (hamburger) via `currentState?.openDrawer()`.
final shellScaffoldKeyProvider = Provider<GlobalKey<ScaffoldState>>(
  (ref) => GlobalKey<ScaffoldState>(),
);

/// Whether the tablet persistent sidebar is collapsed. Phones don't use a
/// sidebar, so this flag is only meaningful in the tablet layout.
final sidebarCollapsedProvider = StateProvider<bool>((ref) => true);

/// Active [StatefulNavigationShell] branch index (see [nav_branches.dart]).
/// Updated by [HosannaShell] so tool pages (e.g. metronome) can pause work
/// when the user switches away while the IndexedStack keeps them alive.
final shellBranchIndexProvider = StateProvider<int>((ref) => 0);

/// When false, the shell hides the floating Songs/Services nav pill (e.g.
/// while a modal bottom sheet is open so it does not cover sheet actions).
final shellNavVisibleProvider = StateProvider<bool>((ref) => true);

final serviceAnnotationRepositoryProvider =
    Provider<ServiceAnnotationRepository>((ref) {
      return ServiceAnnotationRepository(ref.watch(hosannaApiProvider));
    });
