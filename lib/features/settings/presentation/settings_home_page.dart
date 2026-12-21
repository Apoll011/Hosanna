import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/settings_controller.dart';
import '../../../app/shell_leading_button.dart';
import '../../../app/theme.dart';
import '../../../app/providers.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../assignments/domain/assignment_requests_controller.dart';
import '../../auth/domain/auth_controller.dart';
import '../../notifications/domain/notification_route.dart';
import '../../input/pedal_bindings.dart';
import '../../songs/data/song_repository.dart';
import '../../songs/domain/chordpro/instruments/instruments.dart';
import '../../songs/presentation/chordpro/instrument_selector.dart';
import '../../songs/presentation/chordpro/song_display_settings.dart';

class SettingsHomePage extends ConsumerWidget {
  const SettingsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final display = ref.watch(songDisplaySettingsProvider);
    final sync = ref.watch(syncControllerProvider);
    final org = auth.organization;
    final user = auth.session?.user;
    final songs = ref.watch(songsStreamProvider).valueOrNull?.length ?? 0;
    final pendingAssignments = ref.watch(
      assignmentRequestsControllerProvider.select(
        (state) => state.pendingCount,
      ),
    );

    String localeName() => switch (settings.localeCode) {
      'pt' => 'Português',
      'en' => 'English',
      'es' => 'Español',
      _ => l10n.settingsLanguageSystem,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        leading: const ShellLeadingButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SettingsProfileCard(
            name: user?.name ?? '—',
            email: user?.email ?? '—',
            orgName: org?.name ?? l10n.settingsNoActiveOrg,
            imageUrl: user?.image,
            inactive: !auth.hasActiveSubscription,
            onTap: () => context.push('/settings/account'),
          ),
          const SizedBox(height: 20),
          SettingsGroup(
            children: [
              SettingsNavRow(
                icon: LucideIcons.bookOpen,
                title: l10n.settingsReading,
                status:
                    '${l10n.songFontSize} ${display.fontSize.toInt()} · ${display.showChords ? l10n.songShowChords : l10n.settingsOff}',
                onTap: () => context.push('/settings/reading'),
              ),
              SettingsNavRow(
                icon: LucideIcons.music2,
                title: l10n.settingsInstrumentCategory,
                status: instrumentRegistry
                    .resolve(display.instrument)
                    .localizedLabel(l10n),
                onTap: () => context.push('/settings/instrument'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsGroup(
            children: [
              SettingsNavRow(
                icon: LucideIcons.calendarDays,
                title: l10n.settingsStage,
                status: [
                  if (settings.musicianMode) l10n.settingsMusicianMode,
                  if (settings.keepScreenAwake) l10n.settingsKeepAwake,
                ].join(' · '),
                onTap: () => context.push('/settings/stage'),
              ),
              SettingsNavRow(
                icon: LucideIcons.keyboard,
                title: l10n.settingsPedal,
                status: settings.pedalEnabled
                    ? '${_presetName(settings.pedalPreset, l10n)} · ${settings.pedalActionMode == PedalActionMode.navigateSongs ? l10n.settingsPedalActionNavigate : l10n.settingsPedalActionScroll}'
                    : l10n.settingsOff,
                onTap: () => context.push('/settings/pedal'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsGroup(
            children: [
              SettingsNavRow(
                icon: LucideIcons.building2,
                title: l10n.settingsOrganization,
                status: auth.hasActiveSubscription
                    ? org?.name ?? l10n.settingsNoActiveOrg
                    : l10n.settingsSubscriptionInactive,
                onTap: () => context.push('/settings/organisation'),
              ),
              SettingsNavRow(
                icon: LucideIcons.cloud,
                title: l10n.settingsSyncOffline,
                status: switch (sync.status) {
                  SyncStatus.syncing => l10n.syncSyncing,
                  SyncStatus.offline => l10n.syncOffline,
                  SyncStatus.error => l10n.syncError,
                  _ => '${l10n.syncSynced} · $songs',
                },
                onTap: () => context.push('/settings/sync'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsGroup(
            children: [
              SettingsNavRow(
                icon: LucideIcons.clipboardCheck,
                title: l10n.navAssignments,
                status: pendingAssignments > 0
                    ? l10n.agendaRequestsPendingCount(pendingAssignments)
                    : l10n.agendaRequestsAllCaughtUpBody,
                onTap: () => context.push(kAssignmentRequestsLocation),
              ),
              const _NotificationSettingsRow(),
              SettingsNavRow(
                icon: LucideIcons.palette,
                title: l10n.settingsAppearanceLanguage,
                status:
                    '${_themeName(settings.themeMode, l10n)} · ${localeName()}',
                onTap: () => context.push('/settings/appearance'),
              ),
              SettingsNavRow(
                icon: LucideIcons.shield,
                title: l10n.settingsPrivacyAbout,
                status: l10n.settingsAnalytics,
                onTap: () => context.push('/settings/privacy'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsGroup(
            children: [
              SettingsNavRow(
                icon: LucideIcons.logOut,
                title: l10n.authSignOut,
                status: '',
                danger: true,
                onTap: () => _confirmSignOut(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _presetName(PedalPreset preset, AppLocalizations l10n) =>
      switch (preset) {
        PedalPreset.universal => l10n.settingsPedalPresetUniversal,
        PedalPreset.airTurn => l10n.settingsPedalPresetAirTurn,
        PedalPreset.blueTurn => l10n.settingsPedalPresetBlueTurn,
        PedalPreset.donner => l10n.settingsPedalPresetDonner,
        PedalPreset.custom => l10n.settingsPedalPresetCustom,
      };

  static String _themeName(AppThemeMode mode, AppLocalizations l10n) =>
      switch (mode) {
        AppThemeMode.system => l10n.settingsThemeSystem,
        AppThemeMode.light => l10n.settingsThemeLight,
        AppThemeMode.dark => l10n.settingsThemeDark,
      };

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.authSignOut),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.settingsCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.authSignOut),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }
}

class _NotificationSettingsRow extends ConsumerStatefulWidget {
  const _NotificationSettingsRow();

  @override
  ConsumerState<_NotificationSettingsRow> createState() =>
      _NotificationSettingsRowState();
}

class _NotificationSettingsRowState
    extends ConsumerState<_NotificationSettingsRow> {
  bool _saving = false;
  bool? _optimisticEnabled;

  Future<void> _setEnabled(bool enabled) async {
    setState(() {
      _saving = true;
      _optimisticEnabled = enabled;
    });
    final auth = ref.read(authControllerProvider.notifier);
    try {
      await auth.recordNotificationConsent(enabled);
      if (enabled) await ref.read(fcmServiceProvider).requestPermission();
      await auth.setNotify(enabled);
    } catch (_) {
      if (mounted) setState(() => _optimisticEnabled = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).commonError)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _optimisticEnabled = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final serverEnabled =
        ref.watch(authControllerProvider).session?.notify ?? true;
    final enabled = _optimisticEnabled ?? serverEnabled;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(
            LucideIcons.bellRing,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsNotifications),
                Text(
                  l10n.settingsNotificationsDesc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: enabled, onChanged: _saving ? null : _setEnabled),
        ],
      ),
    );
  }
}

class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    super.key,
    required this.name,
    required this.email,
    required this.orgName,
    required this.imageUrl,
    required this.inactive,
    required this.onTap,
  });

  final String name;
  final String email;
  final String orgName;
  final String? imageUrl;
  final bool inactive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                foregroundImage: imageUrl?.isNotEmpty == true
                    ? CachedNetworkImageProvider(imageUrl!)
                    : null,
                child: Text(initials.isEmpty ? '?' : initials),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(email, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(orgName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (inactive) ...[
                const SizedBox(width: 8),
                Icon(
                  LucideIcons.circleAlert,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
              const SizedBox(width: 4),
              const Icon(LucideIcons.chevronRight, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                indent: 56,
                color: theme.colorScheme.outlineVariant,
              ),
            children[index],
          ],
        ],
      ),
    );
  }
}

class SettingsNavRow extends StatelessWidget {
  const SettingsNavRow({
    super.key,
    required this.icon,
    required this.title,
    required this.status,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String status;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = danger
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: TextStyle(color: danger ? color : null),
                      ),
                      if (status.isNotEmpty)
                        Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(LucideIcons.chevronRight, size: 18, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
