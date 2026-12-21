import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/analytics/analytics.dart';
import '../core/auth/two_factor_required_exception.dart';
import '../features/agenda/presentation/agenda_event_page.dart';
import '../features/agenda/presentation/agenda_page.dart';
import '../features/assignments/presentation/assignment_request_detail.dart';
import '../features/assignments/presentation/assignment_requests_page.dart';
import '../features/auth/domain/auth_controller.dart';
import '../features/auth/presentation/email_verification_page.dart';
import '../features/auth/presentation/forgot_password_page.dart';
import '../features/auth/presentation/reset_password_page.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/auth/presentation/sign_up_page.dart';
import '../features/auth/presentation/two_factor_page.dart';
import '../features/circle_of_fifths/presentation/circle_of_fifths_page.dart';
import '../features/collections/presentation/collection_detail_page.dart';
import '../features/collections/presentation/collections_page.dart';
import '../features/folders/presentation/folder_browser_page.dart';
import '../features/metronome/presentation/metronome_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/setup/data/setup_controller.dart';
import '../features/setup/presentation/setup_page.dart';
import '../features/services/presentation/next_service_page.dart';
import '../features/services/presentation/service_detail_page.dart';
import '../features/services/presentation/service_list_page.dart';
import '../features/tuner/presentation/tuner_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/settings/presentation/settings_home_page.dart';
import '../l10n/generated/app_localizations.dart';
import '../features/songs/presentation/ai_import/ai_import_models.dart';
import '../features/songs/presentation/ai_import/ai_import_nav.dart';
import '../features/songs/presentation/ai_import/ai_import_progress_page.dart';
import '../features/songs/presentation/ai_import/ai_import_review_page.dart';
import '../features/songs/presentation/ai_import/ai_import_source_page.dart';
import '../features/songs/presentation/song_detail_page.dart';
import '../features/songs/presentation/song_editor_page.dart';
import '../features/songs/presentation/song_library_page.dart';
import '../shared/widgets/hosanna_logo.dart';
import 'nav_branches.dart';
import 'settings_controller.dart';
import 'shell.dart';

bool _isAuthRoute(String path) {
  return path == '/sign-in' ||
      path == '/sign-up' ||
      path == '/forgot-password' ||
      path == '/reset-password' ||
      path == '/verify-email' ||
      path == '/two-factor';
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(setupControllerProvider, (_, _) => refresh.value++);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    observers: [AnalyticsRouteObserver()],
    errorBuilder: (context, state) => _RouteErrorPage(state: state),
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final setupComplete = ref.read(setupControllerProvider);
      final homePath = homePathFor(
        musicianMode: ref.read(settingsControllerProvider).musicianMode,
      );
      final path = state.uri.path;
      final loading = auth.status == AuthStatus.loading;
      final loggedIn = auth.isAuthenticated;
      final hasOrg = auth.organization != null;
      final onAuthRoute = _isAuthRoute(path);

      if (loading) return path == '/splash' ? null : '/splash';

      if (!loggedIn) {
        return onAuthRoute ? null : '/sign-in';
      }

      // Signed in but the active organization is still being fetched — show a
      // loading screen rather than flashing the onboarding/join-org page.
      if (auth.resolvingOrganization) {
        return path == '/splash' ? null : '/splash';
      }

      if (onAuthRoute) {
        if (!hasOrg) return '/onboarding';
        return setupComplete ? homePath : '/setup';
      }

      if (!hasOrg) {
        // Org-less users may only see onboarding until they join one.
        return path == '/onboarding' ? null : '/onboarding';
      }

      if (!setupComplete) {
        return path == '/setup' ? null : '/setup';
      }

      // Has an org + finished setup — leave the pre-app screens.
      if (path == '/onboarding' || path == '/setup' || path == '/splash') {
        return homePath;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const _SplashPage()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInPage()),
      GoRoute(path: '/sign-up', builder: (_, _) => const SignUpPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) =>
            ResetPasswordPage(token: state.uri.queryParameters['token'] ?? ''),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (_, _) => const EmailVerificationPage(),
      ),
      GoRoute(
        path: '/two-factor',
        builder: (_, state) => TwoFactorPage(
          methods: state.extra is List<TwoFactorMethod>
              ? state.extra! as List<TwoFactorMethod>
              : TwoFactorMethod.values,
        ),
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: '/setup', builder: (_, _) => const SetupPage()),
      GoRoute(
        path: '/account/assignment-requests',
        builder: (_, state) {
          final eventId = state.uri.queryParameters['eventId']?.trim() ?? '';
          if (eventId.isNotEmpty) {
            return AssignmentRequestDetailPage(eventId: eventId);
          }
          return const AssignmentRequestsPage();
        },
        routes: [
          GoRoute(
            path: ':eventId',
            builder: (_, state) => AssignmentRequestDetailPage(
              eventId: state.pathParameters['eventId']!,
            ),
          ),
        ],
      ),
      // Branch order must match the constants in nav_branches.dart in
      // nav_branches.dart (used by the shell + sidebar).
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            HosannaShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/songs',
                builder: (_, _) => const SongLibraryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/services',
                builder: (_, _) => const ServiceListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/metronome',
                builder: (_, _) => const MetronomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/circle-of-fifths',
                builder: (_, _) => const CircleOfFifthsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/folders',
                builder: (_, _) => const FolderBrowserPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/collections',
                builder: (_, _) => const CollectionsPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => CollectionDetailPage(
                      collectionId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                redirect: (_, state) {
                  final tab = state.uri.queryParameters['tab'];
                  return switch (tab) {
                    'workspace' => '/settings/organisation',
                    'service' || 'preferences' => '/settings/stage',
                    'appearance' => '/settings/appearance',
                    'account' => '/settings/account',
                    _ => null,
                  };
                },
                builder: (_, _) => const SettingsHomePage(),
                routes: [
                  GoRoute(
                    path: 'account',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.account,
                      title: AppLocalizations.of(context).authAccount,
                      category: 'account',
                    ),
                  ),
                  GoRoute(
                    path: 'reading',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.song,
                      title: AppLocalizations.of(context).settingsReading,
                      category: 'reading',
                    ),
                  ),
                  GoRoute(
                    path: 'instrument',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.song,
                      title: AppLocalizations.of(context)
                          .settingsInstrumentCategory,
                      category: 'instrument',
                    ),
                  ),
                  GoRoute(
                    path: 'stage',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.service,
                      title: AppLocalizations.of(context).settingsStage,
                      category: 'stage',
                    ),
                  ),
                  GoRoute(
                    path: 'pedal',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.service,
                      title: AppLocalizations.of(context).settingsPedal,
                      category: 'pedal',
                    ),
                  ),
                  GoRoute(
                    path: 'organisation',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.workspace,
                      title: AppLocalizations.of(context).settingsOrganization,
                      category: 'organisation',
                    ),
                  ),
                  GoRoute(
                    path: 'sync',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.workspace,
                      title: AppLocalizations.of(context).settingsSyncOffline,
                      category: 'sync',
                    ),
                  ),
                  GoRoute(
                    path: 'appearance',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.appearance,
                      title: AppLocalizations.of(context)
                          .settingsAppearanceLanguage,
                      category: 'appearance',
                    ),
                  ),
                  GoRoute(
                    path: 'privacy',
                    builder: (context, _) => SettingsPage(
                      initialTab: SettingsTab.account,
                      title: AppLocalizations.of(context).settingsPrivacyAbout,
                      category: 'privacy',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/agenda',
                builder: (_, state) => const AgendaPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        AgendaEventPage(eventId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/tuner', builder: (_, _) => const TunerPage()),
            ],
          ),
        ],
      ),
      // Static song paths before `/songs/:id` so "new" / "import" are not
      // swallowed as ids.
      GoRoute(
        path: '/songs/new',
        builder: (_, state) {
          final q = state.uri.queryParameters;
          final extra = state.extra;
          String? title = q['title'];
          String? artist = q['artist'];
          String? content = q['content'];
          String? folderId = q['folderId'];
          if (extra is Map) {
            title ??= extra['title'] as String?;
            artist ??= extra['artist'] as String?;
            content ??= extra['content'] as String?;
            folderId ??= extra['folderId'] as String?;
          }
          return SongEditorPage(
            initialTitle: title,
            initialArtist: artist,
            initialContent: content,
            initialFolderId: folderId,
          );
        },
      ),
      GoRoute(
        path: '/songs/import/ai',
        builder: (_, state) {
          String? folderId = state.uri.queryParameters['folderId'];
          final extra = state.extra;
          if (extra is Map) {
            folderId ??= extra['folderId'] as String?;
          }
          return AiImportSourcePage(folderId: folderId);
        },
      ),
      GoRoute(
        path: '/songs/import/ai/progress',
        builder: (_, state) {
          final extra = state.extra;
          if (extra is! AiImportJobRequest) {
            // Avoid nesting a second source page on a dead progress route.
            return const AiImportMissingPayloadRedirect();
          }
          return AiImportProgressPage(request: extra);
        },
      ),
      GoRoute(
        path: '/songs/import/ai/review',
        builder: (_, state) {
          final extra = state.extra;
          if (extra is! AiImportDraft) {
            return const AiImportMissingPayloadRedirect();
          }
          return AiImportReviewPage(draft: extra);
        },
      ),
      GoRoute(
        path: '/songs/:id/edit',
        builder: (_, state) =>
            SongEditorPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/songs/:id',
        builder: (_, state) =>
            SongDetailPage(songId: state.pathParameters['id']!),
      ),
      // Declared before `/services/:id` so the launcher shortcut
      // (`hosanna://services/next`) isn't swallowed by the id route; the page
      // replaces itself with the resolved service.
      GoRoute(
        path: '/services/next',
        builder: (_, _) => const NextServicePage(),
      ),
      GoRoute(
        path: '/services/:id',
        builder: (_, state) =>
            ServiceDetailPage(serviceId: state.pathParameters['id']!),
      ),
    ],
  );
});

class _RouteErrorPage extends ConsumerWidget {
  const _RouteErrorPage({required this.state});

  final GoRouterState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.commonError,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                state.uri.toString(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go(
                  homePathFor(
                    musicianMode: ref
                        .read(settingsControllerProvider)
                        .musicianMode,
                  ),
                ),
                child: Text(l10n.commonGoHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashPage extends StatelessWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primary.withValues(alpha: 0.10),
              scheme.surface,
              scheme.surface,
            ],
            stops: const [0, 0.4, 1],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HosannaLogo(size: 96),
              const SizedBox(height: 28),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
