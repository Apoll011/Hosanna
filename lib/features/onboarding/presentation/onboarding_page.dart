import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/design/illustrations.dart';
import '../../../core/auth/auth_session.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../auth/domain/auth_controller.dart';
import '../../auth/presentation/auth_scaffold.dart';
import '../../auth/presentation/auth_ui_utils.dart';
import '../../setup/data/setup_controller.dart';

/// Shown when a user is signed in but has no organization: lists the pending
/// invitations and lets them accept/reject. Deliberately has **no** create-org
/// flow — joining an existing church is the only path here.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  bool _loading = true;
  bool _needsEmailVerification = false;
  bool _resendingVerification = false;
  String? _error;
  String? _processingId;
  List<OrganizationInvitation> _invitations = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refreshAuth = false}) async {
    setState(() {
      _loading = true;
      _error = null;
      _needsEmailVerification = false;
    });
    try {
      final authNotifier = ref.read(authControllerProvider.notifier);
      if (refreshAuth) {
        await authNotifier.refreshSession();
        if (!mounted) return;
      }
      final authState = ref.read(authControllerProvider);
      if (!authState.isAuthenticated) return;

      if (authState.session?.user.emailVerified == false) {
        setState(() => _needsEmailVerification = true);
        return;
      }

      final all = await authNotifier.listInvitations();
      if (!mounted) return;
      setState(() {
        _invitations = all.where((i) => i.status == 'pending').toList();
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await ref.read(authControllerProvider.notifier).signOut();
        return;
      }
      if (e.code == 'EMAIL_VERIFICATION_REQUIRED_FOR_INVITATION' ||
          (e.statusCode == 403 &&
              ref.read(authControllerProvider).session?.user.emailVerified ==
                  false)) {
        setState(() => _needsEmailVerification = true);
        return;
      }
      setState(() => _error = authErrorMessage(e, AppLocalizations.of(context)));
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = authErrorMessage(e, AppLocalizations.of(context)),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resendVerification() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _resendingVerification = true);
    try {
      await ref.read(authControllerProvider.notifier).sendVerificationEmail();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authEmailVerificationSent)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(e, l10n))),
      );
    } finally {
      if (mounted) setState(() => _resendingVerification = false);
    }
  }

  Future<void> _accept(OrganizationInvitation inv) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _processingId = inv.id);
    try {
      // Seed the setup wizard with the invite role before org state flips.
      await ref
          .read(setupControllerProvider.notifier)
          .rememberInviteRole(inv.role);
      await ref.read(authControllerProvider.notifier).acceptInvitation(inv.id);
      // Success: router sends the user to /setup (or /songs if already done).
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(e, l10n))),
      );
    } finally {
      if (mounted) setState(() => _processingId = null);
    }
  }

  Future<void> _reject(OrganizationInvitation inv) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _processingId = inv.id);
    try {
      await ref.read(authControllerProvider.notifier).rejectInvitation(inv.id);
      if (!mounted) return;
      setState(
        () => _invitations = _invitations.where((i) => i.id != inv.id).toList(),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(e, l10n))),
      );
    } finally {
      if (mounted) setState(() => _processingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final empty = !_loading &&
        !_needsEmailVerification &&
        _error == null &&
        _invitations.isEmpty;
    final hasInvites = !_loading &&
        !_needsEmailVerification &&
        _error == null &&
        _invitations.isNotEmpty;

    // One illustration only: empty state owns the copy via scaffold title,
    // so we don't also render EmptyState's duplicate art underneath.
    final title = _needsEmailVerification
        ? l10n.onboardingVerifyEmailTitle
        : empty
            ? l10n.onboardingNoInvites
            : l10n.onboardingTitle;
    final subtitle = _needsEmailVerification
        ? l10n.onboardingVerifyEmailDesc
        : empty
            ? l10n.onboardingNoInvitesDesc
            : l10n.onboardingSubtitle;

    return AuthScaffold(
      title: title,
      subtitle: subtitle,
      heroAsset: _error != null
          ? null
          : _needsEmailVerification
              ? AuthHeroes.verifyEmail
              : HosannaIllustrations.onboardingInvite,
      heroFallbackIcon: _needsEmailVerification
          ? LucideIcons.mailCheck
          : LucideIcons.users,
      showLogo: _error != null,
      showBack: false,
      maxWidth: 480,
      footer: TextButton.icon(
        onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
        icon: const Icon(LucideIcons.logOut),
        label: Text(l10n.onboardingSignOut),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.onboardingLoadingInvites,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          else if (_needsEmailVerification) ...[
            FilledButton.icon(
              onPressed: () => _load(refreshAuth: true),
              icon: const Icon(LucideIcons.refreshCw),
              label: Text(l10n.onboardingCheckAgain),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _resendingVerification ? null : _resendVerification,
              child: _resendingVerification
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.authResendEmail),
            ),
          ]
          else if (_error != null)
            ErrorState(
              title: _error!,
              description: l10n.commonErrorDesc,
              retryLabel: l10n.commonRetry,
              onRetry: _load,
              illustrationAsset: HosannaIllustrations.stateError,
            )
          else if (empty)
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(LucideIcons.refreshCw),
              label: Text(l10n.commonRetry),
            )
          else if (hasInvites) ...[
            Text(
              l10n.onboardingPendingInvites(_invitations.length),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            for (final inv in _invitations)
              _InvitationCard(
                invitation: inv,
                processing: _processingId == inv.id,
                onAccept: () => _accept(inv),
                onReject: () => _reject(inv),
              ),
          ],
        ],
      ),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.invitation,
    required this.processing,
    required this.onAccept,
    required this.onReject,
  });

  final OrganizationInvitation invitation;
  final bool processing;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final orgName = invitation.organizationName ?? invitation.organizationId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      LucideIcons.church,
                      color: scheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          orgName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.onboardingRole}: ${_roleLabel(invitation.role, l10n)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: processing ? null : onReject,
                      child: Text(l10n.onboardingReject),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: processing ? null : onAccept,
                      child: processing
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.onboardingAccept),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _roleLabel(String role, AppLocalizations l10n) {
    final roles = role
        .split(',')
        .map((item) => item.trim().toLowerCase())
        .where((item) => item.isNotEmpty)
        .map((item) => switch (item) {
              'owner' => l10n.settingsOrgRoleOwner,
              'admin' || 'org.admin' => l10n.settingsOrgRoleAdmin,
              'org.member' || 'member' => l10n.settingsOrgRoleMember,
              'music.contributor' => l10n.settingsOrgRoleMusicContributor,
              'music.editor' || 'editor' => l10n.settingsOrgRoleMusicEditor,
              'music.librarian' => l10n.settingsOrgRoleMusicLibrarian,
              'planning.participant' => l10n.settingsOrgRolePlanningParticipant,
              'planning.coordinator' => l10n.settingsOrgRolePlanningCoordinator,
              'planning.lead' || 'team-leader' => l10n.settingsOrgRolePlanningLead,
              'planning.manager' => l10n.settingsOrgRolePlanningManager,
              'platform.ai-user' => l10n.settingsOrgRolePlatformAiUser,
              'platform.notifier' => l10n.settingsOrgRolePlatformNotifier,
              'musician' => l10n.settingsOrgRoleMusician,
              'guest' => l10n.settingsOrgRoleGuest,
              _ => item,
            })
        .toSet()
        .toList();
    return roles.isEmpty ? l10n.settingsOrgRoleMember : roles.join(', ');
  }
}
