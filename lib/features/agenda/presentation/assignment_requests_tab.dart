import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/design/illustrations.dart';
import '../../../app/design/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/hosanna_refresh_indicator.dart';
import '../../../shared/widgets/shell_insets.dart';
import '../domain/assignment_request.dart';
import '../domain/assignment_requests_controller.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Member inbox for responsibility assignments.
///
/// The suite API is the single source of truth: the tab lists what the current
/// member was assigned and submits accept/decline responses through the same
/// endpoint the Auth app uses.
class AssignmentRequestsTab extends ConsumerWidget {
  const AssignmentRequestsTab({
    super.key,
    this.focusEventId,
    this.focusResponsibilityId,
  });

  final String? focusEventId;
  final String? focusResponsibilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    } else if (state.requests.isEmpty && state.error != null) {
      content = ErrorState(
        illustrationAsset: HosannaIllustrations.stateError,
        title: l10n.agendaRequestsRefreshError,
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
      content = _RequestsList(
        state: state,
        focusEventId: focusEventId,
        focusResponsibilityId: focusResponsibilityId,
      );
    }

    return HosannaRefreshIndicator(
      onRefresh: () => _refresh(context, ref),
      child: content,
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    await ref.read(assignmentRequestsControllerProvider.notifier).load();
    if (!context.mounted) return;
    await ref.read(syncControllerProvider.notifier).syncAll();
  }
}

class _RequestsList extends ConsumerWidget {
  const _RequestsList({
    required this.state,
    this.focusEventId,
    this.focusResponsibilityId,
  });

  final AssignmentRequestsState state;
  final String? focusEventId;
  final String? focusResponsibilityId;

  bool _isFocused(AssignmentRequest request) {
    if (focusEventId == null || request.eventId != focusEventId) return false;
    return focusResponsibilityId == null ||
        request.responsibilityId == focusResponsibilityId;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pending = state.pending;
    final history = state.history;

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
          _RefreshErrorBanner(
            message: l10n.agendaRequestsRefreshError,
            onRetry: () => _refresh(context, ref),
          ),
          const SizedBox(height: 16),
        ],
        _SectionHeading(
          title: l10n.agendaRequestsPendingSection,
          count: pending.length,
        ),
        const SizedBox(height: 10),
        if (pending.isEmpty)
          _AllCaughtUpCard(message: l10n.agendaRequestsAllCaughtUpBody)
        else
          for (final request in pending) ...[
            _RequestCard(
              request: request,
              isFocused: _isFocused(request),
              respondingStatus: state.isRespondingTo(request.key)
                  ? state.respondingStatus
                  : null,
              isBusy: state.isResponding,
              onAccept: () => _respond(
                context,
                ref,
                request,
                AssignmentResponseStatus.accepted,
              ),
              onDecline: () => _respond(
                context,
                ref,
                request,
                AssignmentResponseStatus.declined,
              ),
            ),
            const SizedBox(height: 10),
          ],
        if (history.isNotEmpty) ...[
          const SizedBox(height: 18),
          _SectionHeading(title: l10n.agendaRequestsHistorySection),
          const SizedBox(height: 10),
          for (final request in history) ...[
            _RequestCard(
              request: request,
              isFocused: _isFocused(request),
              respondingStatus: null,
              isBusy: false,
              onAccept: null,
              onDecline: null,
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    await ref.read(assignmentRequestsControllerProvider.notifier).load();
    if (!context.mounted) return;
    await ref.read(syncControllerProvider.notifier).syncAll();
  }

  Future<void> _respond(
    BuildContext context,
    WidgetRef ref,
    AssignmentRequest request,
    AssignmentResponseStatus responseStatus,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(assignmentRequestsControllerProvider.notifier);
    try {
      final saved = await controller.respond(request, responseStatus);
      if (!context.mounted || saved == null) return;
      unawaited(controller.load(silent: true));
      unawaited(ref.read(syncControllerProvider.notifier).syncAll());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.agendaRequestsResponseSaved)));
    } on ApiException catch (error) {
      if (!context.mounted) return;
      final message = switch (error) {
        ApiException(statusCode: 409) => l10n.agendaRequestsConflict,
        ApiException(isNetworkError: true) => l10n.commonErrorDesc,
        _ => l10n.agendaRequestsRespondError,
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      unawaited(controller.load(silent: true));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.agendaRequestsRespondError)));
    }
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.respondingStatus,
    required this.isBusy,
    required this.onAccept,
    required this.onDecline,
    this.isFocused = false,
  });

  final AssignmentRequest request;
  final AssignmentResponseStatus? respondingStatus;
  final bool isBusy;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final bool isFocused;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final isPending = request.responseStatus.isPending;
    final serviceName = request.serviceName;
    final responseAt = request.responseAt;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(HosannaSpacing.md),
      decoration: BoxDecoration(
        color: isFocused
            ? scheme.primaryContainer.withValues(alpha: 0.35)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: HosannaRadii.card,
        border: Border.all(
          color: isFocused
              ? scheme.primary.withValues(alpha: 0.55)
              : scheme.outline.withValues(alpha: 0.14),
          width: isFocused ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  request.responsibilityName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StatusBadge(status: request.responseStatus),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            request.eventTitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _MetaLine(
            icon: LucideIcons.calendarDays,
            text:
                '${_formatDate(request.eventDate, locale)}'
                ' · ${_formatTime(request.eventTime, locale)}',
          ),
          if (serviceName != null) ...[
            const SizedBox(height: 6),
            _MetaLine(
              icon: LucideIcons.church,
              text: l10n.agendaRequestsService(serviceName),
            ),
          ],
          const SizedBox(height: 6),
          _MetaLine(
            icon: LucideIcons.userRound,
            text: request.assignedByName == null
                ? l10n.agendaRequestsAssignedByPlanner
                : l10n.agendaRequestsAssignedBy(request.assignedByName!),
          ),
          if (!isPending && responseAt != null) ...[
            const SizedBox(height: 6),
            _MetaLine(
              icon: LucideIcons.checkCircle2,
              text: l10n.agendaRequestsRespondedOn(
                _formatDate(responseAt, locale),
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: isBusy ? null : onAccept,
                  icon: respondingStatus == AssignmentResponseStatus.accepted
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.check, size: 18),
                  label: Text(
                    respondingStatus == AssignmentResponseStatus.accepted
                        ? l10n.agendaRequestsSaving
                        : l10n.agendaRequestsAccept,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: isBusy ? null : onDecline,
                  icon: respondingStatus == AssignmentResponseStatus.declined
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.x, size: 18),
                  label: Text(
                    respondingStatus == AssignmentResponseStatus.declined
                        ? l10n.agendaRequestsSaving
                        : l10n.agendaRequestsDecline,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.error,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final AssignmentResponseStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (background, foreground, label) = switch (status) {
      AssignmentResponseStatus.pending => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        l10n.agendaAssignmentPending,
      ),
      AssignmentResponseStatus.accepted => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        l10n.agendaAssignmentAccepted,
      ),
      AssignmentResponseStatus.declined => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        l10n.agendaAssignmentDeclined,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(HosannaRadii.pill),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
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
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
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

String _formatDate(String raw, String locale) {
  final date = DateTime.tryParse(raw);
  if (date == null) return raw;
  return DateFormat.yMMMEd(locale).format(date.toLocal());
}

String _formatTime(String raw, String locale) {
  final parts = raw.split(':');
  if (parts.length < 2) return raw;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return raw;
  final time = DateTime(2000, 1, 1, hour, minute);
  return DateFormat.Hm(locale).format(time);
}
