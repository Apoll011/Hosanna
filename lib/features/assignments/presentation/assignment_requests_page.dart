import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/design/illustrations.dart';
import '../../../app/design/tokens.dart';
import '../../../app/nav_branches.dart';
import '../../../app/settings_controller.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/hosanna_refresh_indicator.dart';
import '../../../shared/widgets/hosanna_surface.dart';
import '../../../shared/widgets/shell_insets.dart';
import '../../notifications/domain/notification_route.dart';
import '../domain/assignment_request.dart';
import '../domain/assignment_requests_controller.dart';
import 'assignment_request_format.dart';
import 'assignment_request_widgets.dart';

enum _RequestsTab { pending, history }

class AssignmentRequestsPage extends ConsumerStatefulWidget {
  const AssignmentRequestsPage({super.key});

  @override
  ConsumerState<AssignmentRequestsPage> createState() =>
      _AssignmentRequestsPageState();
}

class _AssignmentRequestsPageState extends ConsumerState<AssignmentRequestsPage> {
  _RequestsTab _tab = _RequestsTab.pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(assignmentRequestsControllerProvider);

    final Widget content;
    if (state.isLoading && !state.hasLoaded) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(child: CircularProgressIndicator()),
        ],
      );
    } else if (state.error != null && !state.hasLoaded) {
      content = ErrorState(
        illustrationAsset: HosannaIllustrations.stateError,
        title: l10n.agendaRequestsLoadError,
        description: l10n.commonErrorDesc,
        retryLabel: l10n.commonRetry,
        onRetry: () =>
            ref.read(assignmentRequestsControllerProvider.notifier).load(),
        scrollable: true,
      );
    } else if (state.requests.isEmpty) {
      content = EmptyState(
        illustrationAsset: HosannaIllustrations.emptyAgenda,
        title: l10n.agendaRequestsEmptyTitle,
        description: l10n.agendaRequestsEmptyBody,
        scrollable: true,
      );
    } else {
      content = switch (_tab) {
        _RequestsTab.pending => _PendingList(state: state),
        _RequestsTab.history => _HistoryList(state: state),
      };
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
            context.go(
              homePathFor(
                musicianMode: ref.read(settingsControllerProvider).musicianMode,
              ),
            );
          },
        ),
        title: Text(l10n.agendaRequestsTitle),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: SegmentedButton<_RequestsTab>(
              segments: [
                ButtonSegment(
                  value: _RequestsTab.pending,
                  label: Badge.count(
                    count: state.pendingCount,
                    isLabelVisible: state.pendingCount > 0,
                    child: Text(l10n.agendaRequestsPendingTab),
                  ),
                ),
                ButtonSegment(
                  value: _RequestsTab.history,
                  label: Text(l10n.agendaRequestsHistoryTab),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (selection) =>
                  setState(() => _tab = selection.first),
              showSelectedIcon: false,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: HosannaRefreshIndicator(
              onRefresh: _refresh,
              child: content,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    await ref.read(assignmentRequestsControllerProvider.notifier).load();
    if (!mounted) return;
    await ref.read(syncControllerProvider.notifier).syncAll();
  }
}

class _PendingList extends ConsumerWidget {
  const _PendingList({required this.state});

  final AssignmentRequestsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final groups = state.pendingGroups;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + shellBottomContentPadding(context),
      ),
      children: [
        if (state.error != null) ...[
          AssignmentRefreshErrorBanner(
            message: l10n.agendaRequestsRefreshError,
            onRetry: () => _refresh(context, ref),
          ),
          const SizedBox(height: 16),
        ],
        _SectionHeading(
          title: l10n.agendaRequestsPendingSection,
          count: state.pendingCount,
        ),
        const SizedBox(height: 10),
        if (groups.isEmpty)
          _AllCaughtUpCard(message: l10n.agendaRequestsAllCaughtUpBody)
        else
          for (final group in groups) ...[
            _EventGroupCard(
              group: group,
              isHistory: false,
              onTap: () => _openDetail(context, group),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    await ref.read(assignmentRequestsControllerProvider.notifier).load();
    if (!context.mounted) return;
    await ref.read(syncControllerProvider.notifier).syncAll();
  }
}

class _HistoryList extends ConsumerWidget {
  const _HistoryList({required this.state});

  final AssignmentRequestsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final groups = state.historyGroups;

    if (groups.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: EmptyState(
              illustrationAsset: HosannaIllustrations.emptyAgenda,
              title: l10n.agendaRequestsHistoryEmptyTitle,
              description: l10n.agendaRequestsHistoryEmptyBody,
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + shellBottomContentPadding(context),
      ),
      children: [
        if (state.error != null) ...[
          AssignmentRefreshErrorBanner(
            message: l10n.agendaRequestsRefreshError,
            onRetry: () => _refresh(context, ref),
          ),
          const SizedBox(height: 16),
        ],
        _SectionHeading(title: l10n.agendaRequestsHistorySection),
        const SizedBox(height: 10),
        for (final group in groups) ...[
          _EventGroupCard(
            group: group,
            isHistory: true,
            onTap: () => _openDetail(context, group),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    await ref.read(assignmentRequestsControllerProvider.notifier).load();
    if (!context.mounted) return;
    await ref.read(syncControllerProvider.notifier).syncAll();
  }
}

void _openDetail(BuildContext context, AssignmentEventGroup group) {
  context.push(assignmentRequestDetailLocation(group.eventId));
}

class _EventGroupCard extends StatelessWidget {
  const _EventGroupCard({
    required this.group,
    required this.isHistory,
    required this.onTap,
  });

  final AssignmentEventGroup group;
  final bool isHistory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final serviceName = group.serviceName?.trim();
    final showPerRowStatus = group.hasMixedStatuses;
    final responseAt = group.responseAt;

    return HosannaSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(HosannaSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  group.eventTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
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
          const SizedBox(height: 8),
          AssignmentMetaLine(
            icon: LucideIcons.calendarDays,
            text:
                '${formatAssignmentDate(group.eventDate, locale)}'
                ' · ${formatAssignmentTime(group.eventTime, locale)}',
          ),
          if (serviceName != null && serviceName.isNotEmpty) ...[
            const SizedBox(height: 4),
            AssignmentMetaLine(
              icon: LucideIcons.church,
              text: l10n.agendaRequestsService(serviceName),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.agendaRequestsResponsibilitiesLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          for (final request in group.responsibilities)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      responsibilityIcon(request),
                      size: 16,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      request.responsibilityName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (showPerRowStatus) ...[
                    const SizedBox(width: 8),
                    AssignmentStatusBadge(status: request.responseStatus),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AssignmentGroupStatusBadge(status: group.overallStatus),
              if (isHistory && responseAt != null)
                Text(
                  l10n.agendaRequestsRespondedOn(
                    formatAssignmentDate(responseAt, locale),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = this.count;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (count != null && count > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(HosannaRadii.pill),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class _AllCaughtUpCard extends StatelessWidget {
  const _AllCaughtUpCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: HosannaRadii.card,
      ),
      child: Row(
        children: [
          Icon(LucideIcons.checkCircle2, size: 20, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
