import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/design/illustrations.dart';
import '../../../app/providers.dart';
import '../../../app/settings_controller.dart';
import '../../../core/analytics/analytics.dart';
import '../../../app/theme.dart';
import '../../../core/auth/auth_session.dart';
import '../../../core/permissions/permission.dart';
import '../../../core/permissions/roles.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/shell_modal.dart';
import '../../auth/domain/auth_controller.dart';
import '../../input/pedal_bindings.dart';
import '../../services/data/service_repository.dart';
import '../../setup/data/setup_controller.dart';
import '../../songs/data/song_repository.dart';
import '../../songs/presentation/chordpro/instrument_selector.dart';
import '../../songs/presentation/chordpro/song_display_settings.dart';
import '../../songs/domain/chordpro/chord_notation.dart';
import '../../songs/domain/chordpro/instruments/instruments.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

enum SettingsTab { account, workspace, service, song, appearance }

String _pedalPresetName(PedalPreset preset, AppLocalizations l10n) =>
    switch (preset) {
      PedalPreset.universal => l10n.settingsPedalPresetUniversal,
      PedalPreset.airTurn => l10n.settingsPedalPresetAirTurn,
      PedalPreset.blueTurn => l10n.settingsPedalPresetBlueTurn,
      PedalPreset.donner => l10n.settingsPedalPresetDonner,
      PedalPreset.custom => l10n.settingsPedalPresetCustom,
    };

Future<void> showSettingsChoiceSheet<T>({
  required BuildContext context,
  required String title,
  required T selected,
  required List<(T, String)> options,
  required ValueChanged<T> onSelected,
}) async {
  await showShellModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            RadioGroup<T>(
              groupValue: selected,
              onChanged: (value) {
                if (value == null) return;
                onSelected(value);
                Navigator.of(sheetContext).pop();
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (value, label) in options)
                    RadioListTile<T>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(label),
                      value: value,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class SettingsChoiceRow<T> extends StatelessWidget {
  const SettingsChoiceRow({
    super.key,
    required this.title,
    required this.valueLabel,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String title;
  final String valueLabel;
  final T selected;
  final List<(T, String)> options;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(valueLabel),
      trailing: const Icon(LucideIcons.chevronRight, size: 18),
      onTap: () => showSettingsChoiceSheet<T>(
        context: context,
        title: title,
        selected: selected,
        options: options,
        onSelected: onSelected,
      ),
    ),
  );
}

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({
    super.key,
    this.initialTab = SettingsTab.account,
    this.title,
    this.category,
  });

  final SettingsTab initialTab;
  final String? title;
  final String? category;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? l10n.settingsTitle)),
      body: switch (widget.category) {
        'privacy' => const _PrivacyPage(),
        _ => switch (widget.initialTab) {
          SettingsTab.account => _AccountTab(section: widget.category),
          SettingsTab.workspace => _WorkspaceTab(section: widget.category),
          SettingsTab.service => _ServiceTab(section: widget.category),
          SettingsTab.song => _SongTab(section: widget.category),
          SettingsTab.appearance => const _AppearanceTab(),
        },
      },
    );
  }
}

// ── Account tab ─────────────────────────────────────────────────────────────

class _AccountTab extends ConsumerStatefulWidget {
  const _AccountTab({this.section});

  final String? section;

  @override
  ConsumerState<_AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends ConsumerState<_AccountTab> {
  bool _editingName = false;
  bool _editingEmail = false;
  bool _editingPassword = false;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _oldPwdCtrl = TextEditingController();
  final _newPwdCtrl = TextEditingController();
  final _confirmPwdCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _oldPwdCtrl.dispose();
    _newPwdCtrl.dispose();
    _confirmPwdCtrl.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveName() async {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _toast(l10n.settingsNameEmpty);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).updateProfile(name: name);
      setState(() => _editingName = false);
      _toast(l10n.authNameSaved);
    } catch (e) {
      _toast(l10n.commonError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveEmail() async {
    final l10n = AppLocalizations.of(context);
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      _toast(l10n.settingsEmailInvalid);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .changeEmail(newEmail: email);
      setState(() => _editingEmail = false);
      _toast(l10n.settingsEmailChangeSent);
    } catch (e) {
      _toast(l10n.commonError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _savePassword() async {
    final l10n = AppLocalizations.of(context);
    if (_newPwdCtrl.text.length < 8) {
      setState(() => _error = l10n.authPasswordMinLength);
      return;
    }
    if (_newPwdCtrl.text != _confirmPwdCtrl.text) {
      setState(() => _error = l10n.authPasswordsDontMatch);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .changePassword(
            currentPassword: _oldPwdCtrl.text,
            newPassword: _newPwdCtrl.text,
          );
      setState(() => _editingPassword = false);
      _oldPwdCtrl.clear();
      _newPwdCtrl.clear();
      _confirmPwdCtrl.clear();
      _toast(l10n.authPasswordChanged);
    } catch (e) {
      setState(() => _error = l10n.authPasswordChangeError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth.session?.user;
    final org = auth.organization;

    final imageUrl = user?.image;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile card.
        _Card(
          child: Row(
            children: [
              Builder(
                builder: (context) {
                  final hasImage = imageUrl != null && imageUrl.isNotEmpty;
                  return CircleAvatar(
                    radius: 30,
                    foregroundImage: hasImage
                        ? CachedNetworkImageProvider(imageUrl)
                        : null,
                    onForegroundImageError: hasImage
                        ? (exception, stackTrace) {
                            debugPrint('Failed to load avatar: $exception');
                          }
                        : null,
                    child: Text(
                      _initials(user?.name ?? ''),
                      style: theme.textTheme.titleLarge,
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? '—',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? '—',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Name.
        _Card(
          child: _EditableField(
            label: l10n.authName,
            editing: _editingName,
            value: user?.name ?? '—',
            onEdit: () {
              _nameCtrl.text = user?.name ?? '';
              setState(() => _editingName = true);
            },
            onCancel: () => setState(() => _editingName = false),
            onSave: _saveName,
            saving: _saving,
            editor: TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.authName,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Email.
        _Card(
          child: _EditableField(
            label: l10n.authEmail,
            editing: _editingEmail,
            value: user?.email ?? '—',
            onEdit: () {
              _emailCtrl.text = user?.email ?? '';
              setState(() => _editingEmail = true);
            },
            onCancel: () => setState(() => _editingEmail = false),
            onSave: _saveEmail,
            saving: _saving,
            editor: TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: l10n.settingsNewEmail,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Password.
        _Card(
          child: _editingPassword
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SectionLabel(l10n.authChangePassword),
                    const SizedBox(height: 12),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _oldPwdCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.authCurrentPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _newPwdCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.authNewPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _confirmPwdCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: l10n.authConfirmPassword,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              setState(() => _editingPassword = false),
                          child: Text(l10n.settingsCancel),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _saving ? null : _savePassword,
                          child: Text(
                            _saving
                                ? l10n.settingsSaving
                                : l10n.authChangePassword,
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : _ReadonlyRow(
                  label: l10n.authChangePassword,
                  value: '••••••••••••',
                  onEdit: () => setState(() => _editingPassword = true),
                ),
        ),
        const SizedBox(height: 16),

        // Account info.
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionLabel(l10n.authAccount),
              const SizedBox(height: 12),
              _InfoRow(
                label: l10n.settingsUserId,
                value: user?.id ?? '—',
                onTap: user == null
                    ? null
                    : () {
                        Clipboard.setData(ClipboardData(text: user.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.settingsCopied)),
                        );
                      },
              ),
              const SizedBox(height: 8),
              _InfoRow(
                label: l10n.settingsActiveOrg,
                value: org?.name ?? l10n.settingsNoActiveOrg,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(LucideIcons.logOut, color: theme.colorScheme.error),
            title: Text(
              l10n.authSignOut,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _confirmSignOut(context),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final shouldSignOut = await showDialog<bool>(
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
    if (shouldSignOut == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((e) => e[0]).join().toUpperCase();
  }
}

// ── Workspace tab ────────────────────────────────────────────────────────────

class _WorkspaceTab extends ConsumerStatefulWidget {
  const _WorkspaceTab({this.section});

  final String? section;

  @override
  ConsumerState<_WorkspaceTab> createState() => _WorkspaceTabState();
}

class _WorkspaceTabState extends ConsumerState<_WorkspaceTab> {
  List<Organization> _orgs = const [];
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _loadOrgs();
  }

  Future<void> _loadOrgs() async {
    try {
      final orgs = await ref
          .read(authControllerProvider.notifier)
          .listOrganizations();
      if (mounted) setState(() => _orgs = orgs);
    } catch (_) {
      // Non-fatal.
    }
  }

  Future<void> _switchOrg(String slug) async {
    setState(() => _switching = true);
    try {
      final sync = ref.read(syncControllerProvider.notifier);
      // Abort any in-flight push/pull *before* set-active changes the tenant
      // cookie, otherwise a late batch can write the previous church's cursor
      // (or rows) against the new org.
      await sync.prepareOrganizationSwitch();
      if (!mounted) return;
      await ref.read(authControllerProvider.notifier).switchOrganization(slug);
      // Auth listener schedules the wipe+pull on a microtask; flush it, then
      // wait so rapid taps cannot start another switch on half-migrated data.
      await Future<void>.delayed(Duration.zero);
      if (!mounted) return;
      await sync.waitUntilIdle();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).commonError)),
        );
      }
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final org = auth.organization;
    final sync = ref.watch(syncControllerProvider);
    final syncController = ref.read(syncControllerProvider.notifier);
    final songs = ref.watch(songsStreamProvider).valueOrNull ?? const [];
    final services = ref.watch(servicesStreamProvider).valueOrNull ?? const [];

    final lastSync = sync.lastSyncedAt == null
        ? l10n.syncNever
        : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .add_Hm()
              .format(sync.lastSyncedAt!);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.section != 'sync') ...[
          if (!auth.hasActiveSubscription) ...[
            _Card(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    LucideIcons.alertTriangle,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsSubscriptionInactive,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.settingsSubscriptionInactiveDesc,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Organization overview.
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.building,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            org?.name ?? l10n.settingsOrganization,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Slug: ${org?.slug ?? '—'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (org != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: theme.colorScheme.tertiary.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                        child: Text(
                          l10n.settingsActive,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onTertiaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                if (org != null) ...[
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: l10n.settingsRole,
                    value: _organizationRoleName(auth.memberRole, l10n),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(label: l10n.settingsOrgId, value: org.id),
                  const SizedBox(height: 12),
                  _SectionLabel(l10n.settingsOrgPermissions),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (rolesHavePermission(
                        resolveRoles(auth.memberRole),
                        AppPermission.songAccess,
                      ))
                        _PermissionChip(l10n.settingsOrgPermissionSongAccess),
                      if (rolesHavePermission(
                        resolveRoles(auth.memberRole),
                        AppPermission.songUpdate,
                      ))
                        _PermissionChip(l10n.settingsOrgPermissionSongEdit),
                      if (rolesHavePermission(
                        resolveRoles(auth.memberRole),
                        AppPermission.songDelete,
                      ))
                        _PermissionChip(l10n.settingsOrgPermissionSongManage),
                      if (rolesHavePermission(
                        resolveRoles(auth.memberRole),
                        AppPermission.aiUse,
                      ))
                        _PermissionChip(l10n.settingsOrgPermissionAi),
                      if (rolesHavePermission(
                        resolveRoles(auth.memberRole),
                        AppPermission.exportPdf,
                      ))
                        _PermissionChip(l10n.settingsOrgPermissionPdf),
                    ],
                  ),
                ],

                // Org switcher (only if user belongs to several).
                if (_orgs.length > 1) ...[
                  const Divider(height: 24),
                  _SectionLabel(l10n.settingsSwitchOrg),
                  const SizedBox(height: 8),
                  for (final o in _orgs)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(o.name),
                      subtitle: Text(o.slug),
                      trailing: o.slug == org?.slug
                          ? Icon(
                              LucideIcons.checkCircle2,
                              color: theme.colorScheme.primary,
                            )
                          : const Icon(LucideIcons.circle),
                      enabled:
                          !_switching && !sync.isSyncing && o.slug != org?.slug,
                      onTap: () => _switchOrg(o.slug),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (widget.section != 'organisation') ...[
          // Sync.
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.database,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsSyncLibrary,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            l10n.settingsSyncLibraryDesc,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.center,
                  child: FilledButton.icon(
                    onPressed: sync.isSyncing
                        ? null
                        : () => syncController.syncAll(),
                    icon: sync.isSyncing
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(LucideIcons.refreshCw),
                    label: Text(l10n.settingsSyncNow),
                  ),
                ),
                const SizedBox(height: 12),
                _InfoRow(label: l10n.settingsLastSync, value: lastSync),
                const SizedBox(height: 8),
                _InfoRow(
                  label: l10n.settingsSyncState,
                  value: switch (sync.status) {
                    SyncStatus.syncing => l10n.syncSyncing,
                    SyncStatus.synced => l10n.syncSynced,
                    SyncStatus.error => l10n.syncError,
                    SyncStatus.offline => l10n.syncOffline,
                    SyncStatus.idle => l10n.syncSynced,
                  },
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  label: l10n.settingsLocalSongs,
                  value: '${songs.length}',
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  label: l10n.settingsSavedServices,
                  value: '${services.length}',
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ── Service tab ─────────────────────────────────────────────────────────────

class _ServiceTab extends ConsumerWidget {
  const _ServiceTab({this.section});

  final String? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final settingsController = ref.read(settingsControllerProvider.notifier);
    final displayController = ref.read(songDisplaySettingsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (section != 'pedal') ...[
          _Card(
            child: _SwitchRow(
              icon: LucideIcons.music,
              iconColor: theme.colorScheme.onSurfaceVariant,
              title: l10n.settingsMusicianMode,
              subtitle: l10n.settingsMusicianModeDesc,
              value: settings.musicianMode,
              onChanged: (value) {
                settingsController.setMusicianMode(value);
                // Musician mode implies chords; turning it off hides them too.
                displayController.setShowChords(value);
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (section != 'pedal') ...[
          _Card(
            child: _SwitchRow(
              icon: LucideIcons.panelLeft,
              iconColor: theme.colorScheme.onSurfaceVariant,
              title: l10n.settingsServiceOrderSidePanel,
              subtitle: l10n.settingsServiceOrderSidePanelDesc,
              value: settings.serviceOrderSidePanel,
              onChanged: settingsController.setServiceOrderSidePanel,
            ),
          ),
        ],
        if (section != 'pedal' && !settings.musicianMode) ...[
          const SizedBox(height: 12),
          _Card(
            child: _SwitchRow(
              icon: LucideIcons.list,
              iconColor: theme.colorScheme.onSurfaceVariant,
              title: l10n.settingsMinimalLeaderView,
              subtitle: l10n.settingsMinimalLeaderViewDesc,
              value: settings.minimalLeaderView,
              onChanged: settingsController.setMinimalLeaderView,
            ),
          ),
        ],
        if (section != 'pedal') ...[
          const SizedBox(height: 12),
          _Card(
            child: _SwitchRow(
              icon: LucideIcons.smartphone,
              iconColor: theme.colorScheme.onSurfaceVariant,
              title: l10n.settingsKeepAwake,
              subtitle: l10n.settingsKeepAwakeDesc,
              value: settings.keepScreenAwake,
              onChanged: settingsController.setKeepScreenAwake,
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: _SwitchRow(
              icon: LucideIcons.pencil,
              iconColor: theme.colorScheme.onSurfaceVariant,
              title: l10n.settingsSyncAnnotations,
              subtitle: l10n.settingsSyncAnnotationsDesc,
              value: settings.syncAnnotations,
              onChanged: settingsController.setSyncAnnotations,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (section != 'stage') ...[
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SwitchRow(
                  icon: LucideIcons.keyboard,
                  iconColor: theme.colorScheme.onSurfaceVariant,
                  title: l10n.settingsPedalEnabled,
                  subtitle: l10n.settingsPedalEnabledDesc,
                  value: settings.pedalEnabled,
                  onChanged: settingsController.setPedalEnabled,
                ),
                Opacity(
                  opacity: settings.pedalEnabled ? 1 : 0.45,
                  child: IgnorePointer(
                    ignoring: !settings.pedalEnabled,
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        SettingsChoiceRow<PedalActionMode>(
                          title: l10n.settingsPedalActionMode,
                          valueLabel:
                              settings.pedalActionMode ==
                                  PedalActionMode.navigateSongs
                              ? l10n.settingsPedalActionNavigate
                              : l10n.settingsPedalActionScroll,
                          selected: settings.pedalActionMode,
                          options: [
                            (
                              PedalActionMode.navigateSongs,
                              l10n.settingsPedalActionNavigate,
                            ),
                            (
                              PedalActionMode.scrollPage,
                              l10n.settingsPedalActionScroll,
                            ),
                          ],
                          onSelected: settingsController.setPedalActionMode,
                        ),
                        SettingsChoiceRow<PedalPreset>(
                          title: l10n.settingsPedalPreset,
                          valueLabel: _pedalPresetName(
                            settings.pedalPreset,
                            l10n,
                          ),
                          selected: settings.pedalPreset,
                          options: [
                            (
                              PedalPreset.universal,
                              l10n.settingsPedalPresetUniversal,
                            ),
                            (
                              PedalPreset.airTurn,
                              l10n.settingsPedalPresetAirTurn,
                            ),
                            (
                              PedalPreset.blueTurn,
                              l10n.settingsPedalPresetBlueTurn,
                            ),
                            (
                              PedalPreset.donner,
                              l10n.settingsPedalPresetDonner,
                            ),
                            (
                              PedalPreset.custom,
                              l10n.settingsPedalPresetCustom,
                            ),
                          ],
                          onSelected: settingsController.setPedalPreset,
                        ),
                        if (settings.pedalPreset == PedalPreset.custom) ...[
                          _PedalCustomKeyRow(
                            label: l10n.settingsPedalCustomPrev,
                            keyId: settings.pedalCustomPrevKeyId,
                            onCapture: () async {
                              final keyId = await _capturePedalKey(context);
                              if (keyId != null) {
                                settingsController.setPedalCustomPrevKeyId(
                                  keyId,
                                );
                              }
                            },
                          ),
                          _PedalCustomKeyRow(
                            label: l10n.settingsPedalCustomNext,
                            keyId: settings.pedalCustomNextKeyId,
                            onCapture: () async {
                              final keyId = await _capturePedalKey(context);
                              if (keyId != null) {
                                settingsController.setPedalCustomNextKeyId(
                                  keyId,
                                );
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (section != 'pedal') ...[
          Material(
            color: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                await ref.read(setupControllerProvider.notifier).reset();
                if (!context.mounted) return;
                context.go('/setup');
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        HosannaIllustrations.setupWelcome,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 72,
                          height: 72,
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          child: Icon(
                            LucideIcons.sparkles,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsRedoSetup,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.settingsRedoSetupDesc,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Appearance tab ──────────────────────────────────────────────────────────

class _AppearanceTab extends ConsumerWidget {
  const _AppearanceTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final settingsController = ref.read(settingsControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionLabel(l10n.settingsTheme),
              const SizedBox(height: 12),
              SegmentedButton<AppThemeMode>(
                segments: [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    label: Text(l10n.settingsThemeSystem),
                    icon: const Icon(LucideIcons.sunMedium),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    label: Text(l10n.settingsThemeLight),
                    icon: const Icon(LucideIcons.sun),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    label: Text(l10n.settingsThemeDark),
                    icon: const Icon(LucideIcons.moon),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (selection) =>
                    settingsController.setThemeMode(selection.first),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsHighContrast),
                value: settings.highContrast,
                onChanged: settingsController.setHighContrast,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          child: SettingsChoiceRow<String?>(
            title: l10n.settingsLanguageLabel,
            valueLabel: switch (settings.localeCode) {
              'pt' => 'Português',
              'en' => 'English',
              'es' => 'Español',
              _ => l10n.settingsLanguageSystem,
            },
            selected: settings.localeCode,
            options: [
              (null, l10n.settingsLanguageSystem),
              ('pt', 'Português'),
              ('en', 'English'),
              ('es', 'Español'),
            ],
            onSelected: (code) => settingsController.setLocale(code),
          ),
        ),
      ],
    );
  }
}

class _SongTab extends ConsumerWidget {
  const _SongTab({this.section});

  final String? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final display = ref.watch(songDisplaySettingsProvider);
    final controller = ref.read(songDisplaySettingsProvider.notifier);
    final notation = ChordNotationRegistry.resolve(display.chordNotationId);
    final instrument = instrumentRegistry.resolve(display.instrument);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (section != 'instrument') ...[
          _Card(
            child: SettingsChoiceRow<String>(
              title: l10n.songChordNotation,
              valueLabel: _notationName(notation.id, l10n),
              selected: notation.id,
              options: [
                for (final system in ChordNotationRegistry.systems)
                  (system.id, _notationName(system.id, l10n)),
              ],
              onSelected: controller.setChordNotation,
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SectionLabel(
                      '${l10n.songFontSize} (${display.fontSize.toInt()}px)',
                    ),
                    Text(
                      l10n.settingsFontPreview,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: display.fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: display.fontSize
                      .clamp(
                        SongDisplaySettings.minFontSize,
                        SongDisplaySettings.maxFontSize,
                      )
                      .toDouble(),
                  min: SongDisplaySettings.minFontSize,
                  max: SongDisplaySettings.maxFontSize,
                  divisions:
                      ((SongDisplaySettings.maxFontSize -
                                  SongDisplaySettings.minFontSize) /
                              2)
                          .round(),
                  label: display.fontSize.toInt().toString(),
                  onChanged: controller.setFontSize,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.songShowChords),
                  value: display.showChords,
                  onChanged: (_) => controller.toggleShowChords(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.songShowDiagrams),
                  value: display.showDiagrams,
                  onChanged: (_) => controller.toggleDiagrams(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.songTwoColumn),
                  value: display.twoColumn,
                  onChanged: (_) => controller.toggleTwoColumn(),
                ),
              ],
            ),
          ),
        ],
        if (section != 'reading') ...[
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(instrument.icon, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      l10n.songInstrument,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InstrumentSelector(
                  selected: display.instrument,
                  onChanged: controller.setInstrument,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _InstrumentSettingsCard(
            instrumentId: display.instrument,
            preference: display.currentInstrumentPreference,
            onChanged: (pref) =>
                controller.updateInstrumentPreference(display.instrument, pref),
          ),
        ],
      ],
    );
  }

  String _notationName(String id, AppLocalizations l10n) => switch (id) {
    'latin' => l10n.songChordNotationLatin,
    'german' => l10n.songChordNotationGerman,
    'sargam' => l10n.songChordNotationSargam,
    'nashville' => l10n.songChordNotationNashville,
    _ => l10n.songChordNotationInternational,
  };
}

Future<List<CustomTuningString>?> _editCustomTuning(
  BuildContext context,
  List<CustomTuningString>? current,
  AppLocalizations l10n,
) async {
  final controller = TextEditingController(
    text:
        current
            ?.map(
              (string) => [
                string.note,
                string.frequency.toString(),
                if (string.name != null) string.name!,
              ].join(','),
            )
            .join('\n') ??
        '',
  );
  final formKey = GlobalKey<FormState>();
  List<CustomTuningString> parsed = [];
  final result = await showDialog<List<CustomTuningString>>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.settingsCustomTuning),
      content: SizedBox(
        width: 420,
        child: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            minLines: 4,
            maxLines: 10,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: l10n.settingsCustomTuningFormat,
              helperText: l10n.settingsCustomTuningDesc,
              border: const OutlineInputBorder(),
            ),
            validator: (_) {
              parsed = _parseCustomTuning(controller.text);
              return parsed.isEmpty ? l10n.settingsCustomTuningInvalid : null;
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.settingsCancel),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.of(dialogContext).pop(parsed);
            }
          },
          child: Text(l10n.settingsSave),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}

List<CustomTuningString> _parseCustomTuning(String input) {
  final strings = <CustomTuningString>[];
  for (final rawLine in input.split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final fields = line.split(',').map((field) => field.trim()).toList();
    if (fields.length < 2 || fields.length > 3 || fields.first.isEmpty) {
      return const [];
    }
    final frequency = double.tryParse(fields[1]);
    if (frequency == null || !frequency.isFinite || frequency <= 0) {
      return const [];
    }
    strings.add(
      CustomTuningString(
        note: fields.first,
        frequency: frequency,
        name: fields.length == 3 && fields[2].isNotEmpty ? fields[2] : null,
      ),
    );
  }
  return strings;
}

/// Settings that apply only to the currently selected instrument.
class _InstrumentSettingsCard extends StatelessWidget {
  const _InstrumentSettingsCard({
    required this.instrumentId,
    required this.preference,
    required this.onChanged,
  });

  final String instrumentId;
  final InstrumentPreference preference;
  final ValueChanged<InstrumentPreference> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final instrument = instrumentRegistry.resolve(instrumentId);
    final isPiano = instrument.family == InstrumentFamily.keyboard;
    final fretted = instrument is FrettedInstrument ? instrument : null;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(instrument.icon, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.settingsInstrumentConfig} · ${instrument.localizedLabel(l10n)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.settingsInstrumentConfigDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (fretted != null) ...[
            if (fretted.tunings.length > 1) ...[
              Text(
                l10n.settingsTuning,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.settingsTuningDesc,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              FrettedTuningSelector(
                tunings: fretted.tunings,
                selectedId: preference.tuningId ?? fretted.defaultTuning.id,
                onChanged: (id) => onChanged(preference.copyWith(tuningId: id)),
              ),
              const SizedBox(height: 8),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(LucideIcons.audioLines),
              title: Text(l10n.settingsCustomTuning),
              subtitle: Text(
                preference.customTuning == null
                    ? l10n.settingsCustomTuningDesc
                    : l10n.settingsCustomTuningStrings(
                        preference.customTuning!.length,
                      ),
              ),
              trailing: Wrap(
                spacing: 4,
                children: [
                  TextButton(
                    onPressed: () async {
                      final tuning = await _editCustomTuning(
                        context,
                        preference.customTuning,
                        l10n,
                      );
                      if (tuning != null) {
                        onChanged(preference.copyWith(customTuning: tuning));
                      }
                    },
                    child: Text(l10n.settingsEdit),
                  ),
                  if (preference.customTuning != null)
                    IconButton(
                      tooltip: l10n.settingsUseInstrumentTuning,
                      onPressed: () => onChanged(
                        preference.copyWith(clearCustomTuning: true),
                      ),
                      icon: const Icon(LucideIcons.rotateCcw, size: 18),
                    ),
                ],
              ),
            ),
            if (instrumentId == 'bass') ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsBassRootNotes),
                subtitle: Text(l10n.settingsBassRootNotesDesc),
                value: preference.bassVoicingStyle == BassVoicingStyle.roots,
                onChanged: (v) => onChanged(
                  preference.copyWith(
                    bassVoicingStyle: v
                        ? BassVoicingStyle.roots
                        : BassVoicingStyle.chords,
                  ),
                ),
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsShowFingerNumbers),
              subtitle: Text(l10n.settingsShowFingerNumbersDesc),
              value: preference.showFingerNumbers,
              onChanged: (v) =>
                  onChanged(preference.copyWith(showFingerNumbers: v)),
            ),
            if (instrument.supportsCapo)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsShowCapoMarker),
                subtitle: Text(l10n.settingsShowCapoMarkerDesc),
                value: preference.showCapoMarker,
                onChanged: (v) =>
                    onChanged(preference.copyWith(showCapoMarker: v)),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsShowStringLabels),
              subtitle: Text(l10n.settingsShowStringLabelsDesc),
              value: preference.showStringLabels,
              onChanged: (v) =>
                  onChanged(preference.copyWith(showStringLabels: v)),
            ),
          ],
          if (isPiano) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsPianoCompactVoicing),
              subtitle: Text(l10n.settingsPianoCompactVoicingDesc),
              value: preference.pianoVoicingStyle == PianoVoicingStyle.compact,
              onChanged: (v) => onChanged(
                preference.copyWith(
                  pianoVoicingStyle: v
                      ? PianoVoicingStyle.compact
                      : PianoVoicingStyle.full,
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsPianoSlashSplit),
              subtitle: Text(l10n.settingsPianoSlashSplitDesc),
              value: preference.pianoSlashSplitHands,
              onChanged: (v) =>
                  onChanged(preference.copyWith(pianoSlashSplitHands: v)),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrivacyPage extends ConsumerWidget {
  const _PrivacyPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _AnalyticsPreferenceCard(),
        const SizedBox(height: 12),
        _Card(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 48,
                leading: const Icon(LucideIcons.shieldCheck),
                title: Text(l10n.settingsPrivacyPolicy),
                trailing: const Icon(LucideIcons.externalLink, size: 18),
                onTap: () => launchUrl(
                  Uri.parse('https://hosanna.live/privacy'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 48,
                leading: const Icon(LucideIcons.fileText),
                title: Text(l10n.settingsTermsOfService),
                trailing: const Icon(LucideIcons.externalLink, size: 18),
                onTap: () => launchUrl(
                  Uri.parse('https://hosanna.live/terms'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          child: FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) => _InfoRow(
              label: l10n.settingsVersion,
              value: snapshot.data == null
                  ? '—'
                  : '${snapshot.data!.version} (${snapshot.data!.buildNumber})',
            ),
          ),
        ),
      ],
    );
  }
}

class _AnalyticsPreferenceCard extends ConsumerWidget {
  const _AnalyticsPreferenceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _Card(
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(LucideIcons.chartNoAxesColumn),
        title: Text(l10n.settingsAnalytics),
        subtitle: Text(l10n.settingsAnalyticsDescription),
        value: ref.watch(settingsControllerProvider).analyticsEnabled,
        onChanged: (enabled) async {
          ref
              .read(settingsControllerProvider.notifier)
              .setAnalyticsEnabled(enabled);
          final config = ref.read(appConfigProvider);
          final analytics = AnalyticsService.instance;
          if (enabled && config.postHogApiKey.isNotEmpty) {
            await analytics.init(
              apiKey: config.postHogApiKey,
              host: config.postHogHost,
            );
          }
          await analytics.setEnabled(enabled);
          if (enabled) await analytics.track(const AppLaunched());
        },
      ),
    );
  }
}

// ── Shared widgets ──────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

String _organizationRoleName(String? role, AppLocalizations l10n) {
  final roles = resolveRoles(role);
  if (roles.length == 1 && roles.first == AppRole.orgMember) return '—';
  if (roles.isEmpty) return '—';
  return roles
      .map(
        (item) => switch (item) {
          AppRole.owner => l10n.settingsOrgRoleOwner,
          AppRole.admin || AppRole.orgAdmin => l10n.settingsOrgRoleAdmin,
          AppRole.orgMember => l10n.settingsOrgRoleMember,
          AppRole.musicContributor => l10n.settingsOrgRoleMusicContributor,
          AppRole.musicEditor => l10n.settingsOrgRoleMusicEditor,
          AppRole.musicLibrarian => l10n.settingsOrgRoleMusicLibrarian,
          AppRole.planningParticipant =>
            l10n.settingsOrgRolePlanningParticipant,
          AppRole.planningCoordinator =>
            l10n.settingsOrgRolePlanningCoordinator,
          AppRole.planningAdministrator =>
            l10n.settingsOrgRolePlanningAdministrator,
          AppRole.planningLead => l10n.settingsOrgRolePlanningLead,
          AppRole.planningManager => l10n.settingsOrgRolePlanningManager,
          AppRole.platformAiUser => l10n.settingsOrgRolePlatformAiUser,
          AppRole.platformNotifier => l10n.settingsOrgRolePlatformNotifier,
        },
      )
      .toSet()
      .join(', ');
}

class _PermissionChip extends StatelessWidget {
  const _PermissionChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(label),
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label.toUpperCase(),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label: ',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              Icon(
                LucideIcons.copy,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReadonlyRow extends StatelessWidget {
  const _ReadonlyRow({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionLabel(label),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: onEdit,
          icon: const Icon(LucideIcons.pencil, size: 16),
          label: Text(l10n.settingsEdit),
        ),
      ],
    );
  }
}

class _EditableField extends StatelessWidget {
  const _EditableField({
    required this.label,
    required this.editing,
    required this.value,
    required this.onEdit,
    required this.onCancel,
    required this.onSave,
    required this.saving,
    required this.editor,
  });

  final String label;
  final bool editing;
  final String value;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final bool saving;
  final Widget editor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (editing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          editor,
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: onCancel, child: Text(l10n.settingsCancel)),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: saving ? null : onSave,
                child: Text(saving ? l10n.settingsSaving : l10n.settingsSave),
              ),
            ],
          ),
        ],
      );
    }
    return _ReadonlyRow(label: label, value: value, onEdit: onEdit);
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _PedalCustomKeyRow extends StatelessWidget {
  const _PedalCustomKeyRow({
    required this.label,
    required this.keyId,
    required this.onCapture,
  });

  final String label;
  final int? keyId;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final value = keyId == null
        ? l10n.settingsPedalCustomUnset
        : describeLogicalKey(LogicalKeyboardKey(keyId!));

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(
        value,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: TextButton(
        onPressed: onCapture,
        child: Text(l10n.settingsEdit),
      ),
    );
  }
}

Future<int?> _capturePedalKey(BuildContext context) {
  return showDialog<int>(
    context: context,
    builder: (context) => const _PedalKeyCaptureDialog(),
  );
}

class _PedalKeyCaptureDialog extends StatefulWidget {
  const _PedalKeyCaptureDialog();

  @override
  State<_PedalKeyCaptureDialog> createState() => _PedalKeyCaptureDialogState();
}

class _PedalKeyCaptureDialogState extends State<_PedalKeyCaptureDialog> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final key = event.logicalKey;
    // Ignore pure modifiers so the user can still cancel with the dialog button.
    if (key == LogicalKeyboardKey.shift ||
        key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight ||
        key == LogicalKeyboardKey.control ||
        key == LogicalKeyboardKey.controlLeft ||
        key == LogicalKeyboardKey.controlRight ||
        key == LogicalKeyboardKey.alt ||
        key == LogicalKeyboardKey.altLeft ||
        key == LogicalKeyboardKey.altRight ||
        key == LogicalKeyboardKey.meta ||
        key == LogicalKeyboardKey.metaLeft ||
        key == LogicalKeyboardKey.metaRight ||
        key == LogicalKeyboardKey.escape) {
      return false;
    }
    if (!mounted) return false;
    Navigator.of(context).pop(key.keyId);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.settingsPedalCustomCaptureTitle),
      content: Text(l10n.settingsPedalCustomCaptureMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.settingsPedalCustomCaptureCancel),
        ),
      ],
    );
  }
}
