import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/design/illustrations.dart';
import '../../../app/design/tokens.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/hosanna_refresh_indicator.dart';
import '../../notifications/domain/notification_route.dart';
import '../domain/assignment_request.dart';
import '../domain/assignment_requests_controller.dart';
import 'assignment_request_actions.dart';
import 'assignment_request_format.dart';

class AssignmentRequestDetail extends ConsumerWidget {
  const AssignmentRequestDetail({
    super.key,
    required this.eventId,
    required this.responsibilityId,
  });

  final String eventId;
  final String responsibilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(assignmentRequestsControllerProvider);
    final request = _findRequest(state.requests);

    if (state.isLoading && !state.hasLoaded) {
      return _wrapRefresh(
        context,
        ref,
        ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),
            Center(child: CircularProgressIndicator()),
          ],
        ),
      );
    }

    if (state.error != null && !state.hasLoaded) {
      return _wrapRefresh(
        context,
        ref,
        ErrorState(
          illustrationAsset: HosannaIllustrations.stateError,
          title: l10n.agendaRequestsLoadError,
          description: l10n.commonErrorDesc,
          retryLabel: l10n.commonRetry,
          onRetry: () =>
              ref.read(assignmentRequestsControllerProvider.notifier).load(),
          scrollable: true,
        ),
      );
    }

    if (request == null) {
      if (state.error != null) {
        return _wrapRefresh(
          context,
          ref,
          ErrorState(
            illustrationAsset: HosannaIllustrations.stateError,
            title: l10n.agendaRequestsRefreshError,
            description: l10n.commonErrorDesc,
            retryLabel: l10n.commonRetry,
            onRetry: () =>
                ref.read(assignmentRequestsControllerProvider.notifier).load(),
            scrollable: true,
          ),
        );
      }
      return _wrapRefresh(
        context,
        ref,
        EmptyState(
          illustrationAsset: HosannaIllustrations.emptyAgenda,
          title: l10n.agendaRequestUnavailableTitle,
          description: l10n.agendaRequestUnavailableBody,
          primaryIcon: LucideIcons.clipboardList,
          primaryLabel: l10n.agendaRequestViewAll,
          onPrimary: () => context.go(kAssignmentRequestsLocation),
          scrollable: true,
        ),
      );
    }

    final isPending = request.responseStatus.isPending;
    final respondingStatus = state.isRespondingTo(request.key)
        ? state.respondingStatus
        : null;

    return Column(
      children: [
        Expanded(
          child: _wrapRefresh(
            context,
            ref,
            _DetailContent(
              state: state,
              request: request,
              onRetry: () => ref
                  .read(assignmentRequestsControllerProvider.notifier)
                  .load(),
            ),
          ),
        ),
        if (isPending)
          _ResponseBar(
            respondingStatus: respondingStatus,
            isBusy: state.isResponding,
            onAccept: () => submitAssignmentResponse(
              context,
              ref,
              request,
              AssignmentResponseStatus.accepted,
            ),
            onDecline: () => submitAssignmentResponse(
              context,
              ref,
              request,
              AssignmentResponseStatus.declined,
            ),
          ),
      ],
    );
  }

  AssignmentRequest? _findRequest(List<AssignmentRequest> requests) {
    for (final request in requests) {
      if (request.eventId == eventId &&
          request.responsibilityId == responsibilityId) {
        return request;
      }
    }
    return null;
  }

  Widget _wrapRefresh(BuildContext context, WidgetRef ref, Widget child) {
    return HosannaRefreshIndicator(
      onRefresh: () async {
        await ref.read(assignmentRequestsControllerProvider.notifier).load();
        if (!context.mounted) return;
        await ref.read(syncControllerProvider.notifier).syncAll();
      },
      child: child,
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.state,
    required this.request,
    required this.onRetry,
  });

  final AssignmentRequestsState state;
  final AssignmentRequest request;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isPending = request.responseStatus.isPending;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        28,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (state.error != null) ...[
          _RefreshErrorBanner(
            message: l10n.agendaRequestsRefreshError,
            onRetry: onRetry,
          ),
          const SizedBox(height: 16),
        ],
        _DetailHeader(request: request),
        const SizedBox(height: 28),
        _EventCard(request: request),
        const SizedBox(height: 22),
        Text(
          l10n.agendaRequestYourAssignment,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        _AssignmentCard(request: request),
        if (!isPending) ...[
          const SizedBox(height: 20),
          _AnsweredNotice(request: request),
        ],
      ],
    );
  }
}

class _RefreshErrorBanner extends StatelessWidget {
  const _RefreshErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.5),
        borderRadius: HosannaRadii.card,
      ),
      child: Row(
        children: [
          Icon(LucideIcons.cloudOff, size: 18, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
        ],
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.request});

  final AssignmentRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final inviter = request.assignedByName?.trim();
    final subtitle = inviter == null || inviter.isEmpty
        ? l10n.agendaRequestInvitedByPlanner
        : l10n.agendaRequestInvitedBy(inviter);

    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(LucideIcons.userPlus, size: 30, color: scheme.primary),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.agendaRequestAssignedHeading,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 26,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.request});

  final AssignmentRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final serviceName = request.serviceName?.trim();
    final dateTime =
        '${formatAssignmentDate(request.eventDate, locale)}'
        ' · ${formatAssignmentTime(request.eventTime, locale)}';

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: HosannaRadii.card,
        border: Border.all(color: scheme.outline.withValues(alpha: 0.22)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: HosannaRadii.card,
          onTap: () => context.go('/agenda/${request.eventId}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.calendarDays,
                    size: 22,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.eventTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _MetaLine(icon: LucideIcons.calendarDays, text: dateTime),
                      if (serviceName != null && serviceName.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        _MetaLine(
                          icon: LucideIcons.church,
                          text: l10n.agendaRequestsService(serviceName),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  LucideIcons.chevronRight,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.request});

  final AssignmentRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final description = request.responsibilityDescription?.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: HosannaRadii.card,
        border: Border.all(color: scheme.outline.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _responsibilityIcon(request),
              size: 24,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.responsibilityName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 15, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

IconData _responsibilityIcon(AssignmentRequest request) {
  final text =
      '${request.responsibilityName} ${request.responsibilityDescription ?? ''}'
          .toLowerCase();
  const musicTerms = [
    'music',
    'músic',
    'música',
    'band',
    'vocal',
    'worship',
    'choir',
    'coro',
    'canto',
    'song',
  ];
  if (musicTerms.any(text.contains)) return LucideIcons.music;
  return LucideIcons.clipboardList;
}

class _AnsweredNotice extends StatelessWidget {
  const _AnsweredNotice({required this.request});

  final AssignmentRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final accepted =
        request.responseStatus == AssignmentResponseStatus.accepted;
    final responseAt = request.responseAt;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (accepted ? scheme.primaryContainer : scheme.errorContainer)
            .withValues(alpha: 0.55),
        borderRadius: HosannaRadii.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            accepted ? LucideIcons.checkCircle2 : LucideIcons.xCircle,
            size: 20,
            color: accepted ? scheme.primary : scheme.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  accepted
                      ? l10n.agendaRequestAcceptedNotice
                      : l10n.agendaRequestDeclinedNotice,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (responseAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.agendaRequestsRespondedOn(
                      formatAssignmentDate(responseAt, locale),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponseBar extends StatelessWidget {
  const _ResponseBar({
    required this.respondingStatus,
    required this.isBusy,
    required this.onAccept,
    required this.onDecline,
  });

  final AssignmentResponseStatus? respondingStatus;
  final bool isBusy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final accepting = respondingStatus == AssignmentResponseStatus.accepted;
    final declining = respondingStatus == AssignmentResponseStatus.declined;

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HosannaRadii.md),
    );
    final buttonTextStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 16,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: isBusy ? null : onAccept,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: buttonShape,
                textStyle: buttonTextStyle,
              ),
              child: _ButtonLabel(
                icon: LucideIcons.check,
                label: accepting
                    ? l10n.agendaRequestsSaving
                    : l10n.agendaRequestsAccept,
                loading: accepting,
                indicatorColor: scheme.onPrimary,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: isBusy ? null : onDecline,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: scheme.primary,
                side: BorderSide(
                  color: scheme.primary.withValues(alpha: 0.6),
                  width: 1.2,
                ),
                shape: buttonShape,
                textStyle: buttonTextStyle,
              ),
              child: _ButtonLabel(
                icon: LucideIcons.x,
                label: declining
                    ? l10n.agendaRequestsSaving
                    : l10n.agendaRequestsDecline,
                loading: declining,
                indicatorColor: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    required this.icon,
    required this.label,
    required this.loading,
    required this.indicatorColor,
  });

  final IconData icon;
  final String label;
  final bool loading;
  final Color indicatorColor;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: indicatorColor,
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 21), const SizedBox(width: 8), Text(label)],
    );
  }
}
