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
import '../../../shared/widgets/hosanna_surface.dart';
import '../../notifications/domain/notification_route.dart';
import '../domain/assignment_request.dart';
import '../domain/assignment_requests_controller.dart';
import 'assignment_request_actions.dart';
import 'assignment_request_format.dart';
import 'assignment_request_widgets.dart';

/// Event-centric assignment detail: one event and every responsibility assigned
/// to the current member for that event.
class AssignmentRequestDetailPage extends ConsumerWidget {
  const AssignmentRequestDetailPage({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(assignmentRequestsControllerProvider);
    final group = state.groupForEvent(eventId);

    final Widget body;
    if (state.isLoading && !state.hasLoaded) {
      body = _wrapRefresh(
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
    } else if (state.error != null && !state.hasLoaded) {
      body = _wrapRefresh(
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
    } else if (group == null) {
      body = state.error != null
          ? _wrapRefresh(
              context,
              ref,
              ErrorState(
                illustrationAsset: HosannaIllustrations.stateError,
                title: l10n.agendaRequestsRefreshError,
                description: l10n.commonErrorDesc,
                retryLabel: l10n.commonRetry,
                onRetry: () => ref
                    .read(assignmentRequestsControllerProvider.notifier)
                    .load(),
                scrollable: true,
              ),
            )
          : _wrapRefresh(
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
    } else {
      final isPending = group.isPending;
      final respondingStatus = state.isRespondingToEvent(group.eventId)
          ? state.respondingStatus
          : null;
      body = Column(
        children: [
          Expanded(
            child: _wrapRefresh(
              context,
              ref,
              _DetailContent(
                state: state,
                group: group,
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
              onAccept: () => submitAssignmentGroupResponse(
                context,
                ref,
                group,
                AssignmentResponseStatus.accepted,
              ),
              onDecline: () => submitAssignmentGroupResponse(
                context,
                ref,
                group,
                AssignmentResponseStatus.declined,
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          tooltip: l10n.commonBack,
          onPressed: () {
            if (context.canPop()) {
              context.pop();
              return;
            }
            context.go(kAssignmentRequestsLocation);
          },
        ),
        title: Text(l10n.agendaRequestTitle),
      ),
      body: body,
    );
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
    required this.group,
    required this.onRetry,
  });

  final AssignmentRequestsState state;
  final AssignmentEventGroup group;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        HosannaSpacing.md,
        HosannaSpacing.lg,
        HosannaSpacing.md,
        HosannaSpacing.xl + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.error != null) ...[
                  AssignmentRefreshErrorBanner(
                    message: l10n.agendaRequestsRefreshError,
                    onRetry: onRetry,
                  ),
                  const SizedBox(height: HosannaSpacing.md),
                ],
                _EventHeader(group: group),
                const SizedBox(height: HosannaSpacing.xl),
                Text(
                  l10n.agendaRequestsResponsibilitiesLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: HosannaSpacing.sm),
                _ResponsibilitiesCard(group: group),
                if (!group.isPending) ...[
                  const SizedBox(height: HosannaSpacing.lg),
                  _AnsweredNotice(group: group),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EventHeader extends StatelessWidget {
  const _EventHeader({required this.group});

  final AssignmentEventGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final serviceName = group.serviceName?.trim();
    final assigner = group.assignedByName?.trim();
    final assignerText = assigner != null && assigner.isNotEmpty
        ? l10n.agendaRequestsAssignedBy(assigner)
        : group.hasMultipleAssigners
        ? l10n.agendaRequestsAssignedByMultiple
        : l10n.agendaRequestsAssignedByPlanner;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.eventTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: HosannaSpacing.md),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(HosannaSpacing.md),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(HosannaRadii.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.calendarDays, size: 22, color: scheme.primary),
              const SizedBox(width: HosannaSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatAssignmentDate(group.eventDate, locale),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.clock,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          formatAssignmentTime(group.eventTime, locale),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HosannaSpacing.md),
        if (serviceName != null && serviceName.isNotEmpty) ...[
          AssignmentMetaLine(
            icon: LucideIcons.church,
            text: l10n.agendaRequestsService(serviceName),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
        ],
        AssignmentMetaLine(
          icon: LucideIcons.userRound,
          text: assignerText,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _ResponsibilitiesCard extends StatelessWidget {
  const _ResponsibilitiesCard({required this.group});

  final AssignmentEventGroup group;

  @override
  Widget build(BuildContext context) {
    final showStatuses = group.hasMixedStatuses || !group.isPending;
    return HosannaSurface(
      padding: EdgeInsets.zero,
      elevated: false,
      child: Column(
        children: [
          for (var index = 0; index < group.responsibilities.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                indent: 70,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            _ResponsibilityRow(
              request: group.responsibilities[index],
              showStatus: showStatuses,
            ),
          ],
        ],
      ),
    );
  }
}

class _ResponsibilityRow extends StatelessWidget {
  const _ResponsibilityRow({required this.request, required this.showStatus});

  final AssignmentRequest request;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final description = request.responsibilityDescription?.trim();

    return Padding(
      padding: const EdgeInsets.all(HosannaSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              responsibilityIcon(request),
              size: 22,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: HosannaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.responsibilityName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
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
          if (showStatus) ...[
            const SizedBox(width: HosannaSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: AssignmentStatusBadge(status: request.responseStatus),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnsweredNotice extends StatelessWidget {
  const _AnsweredNotice({required this.group});

  final AssignmentEventGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final count = group.responsibilities.length;
    final status = group.overallStatus;
    final (icon, color, container, message) = switch (status) {
      AssignmentGroupStatus.accepted => (
        LucideIcons.checkCircle2,
        scheme.primary,
        scheme.primaryContainer,
        count == 1
            ? l10n.agendaRequestAcceptedNotice
            : l10n.agendaRequestsGroupAcceptedNotice,
      ),
      AssignmentGroupStatus.declined => (
        LucideIcons.xCircle,
        scheme.error,
        scheme.errorContainer,
        count == 1
            ? l10n.agendaRequestDeclinedNotice
            : l10n.agendaRequestsGroupDeclinedNotice,
      ),
      AssignmentGroupStatus.mixed => (
        LucideIcons.clipboardCheck,
        scheme.onSecondaryContainer,
        scheme.secondaryContainer,
        l10n.agendaRequestsMixedNotice,
      ),
      AssignmentGroupStatus.pending => (
        LucideIcons.clipboardList,
        scheme.onSurfaceVariant,
        scheme.surfaceContainerHighest,
        l10n.agendaAssignmentPending,
      ),
    };
    final responseAt = group.responseAt;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: container.withValues(alpha: 0.55),
        borderRadius: HosannaRadii.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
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
    final tokens = HosannaTokens.of(context);
    final accepting = respondingStatus == AssignmentResponseStatus.accepted;
    final declining = respondingStatus == AssignmentResponseStatus.declined;

    final buttonShape = RoundedRectangleBorder(
      borderRadius: HosannaRadii.button,
    );
    final buttonTextStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 16,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: tokens.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isBusy ? null : onDecline,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: scheme.error,
                        side: BorderSide(
                          color: scheme.error.withValues(alpha: 0.6),
                          width: 1.3,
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
                        indicatorColor: scheme.error,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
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
                  ),
                ],
              ),
            ),
          ),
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
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 21),
        const SizedBox(width: 8),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
