import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/design/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/assignment_request.dart';

IconData responsibilityIcon(AssignmentRequest request) {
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

class AssignmentStatusBadge extends StatelessWidget {
  const AssignmentStatusBadge({super.key, required this.status});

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

class AssignmentGroupStatusBadge extends StatelessWidget {
  const AssignmentGroupStatusBadge({super.key, required this.status});

  final AssignmentGroupStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (background, foreground, label) = switch (status) {
      AssignmentGroupStatus.pending => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        l10n.agendaAssignmentPending,
      ),
      AssignmentGroupStatus.accepted => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        l10n.agendaAssignmentAccepted,
      ),
      AssignmentGroupStatus.declined => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        l10n.agendaAssignmentDeclined,
      ),
      AssignmentGroupStatus.mixed => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        l10n.agendaAssignmentMixed,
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

class AssignmentMetaLine extends StatelessWidget {
  const AssignmentMetaLine({
    super.key,
    required this.icon,
    required this.text,
    this.style,
    this.iconSize = 16,
  });

  final IconData icon;
  final String text;
  final TextStyle? style;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: iconSize, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style:
                style ??
                theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}

class AssignmentRefreshErrorBanner extends StatelessWidget {
  const AssignmentRefreshErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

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
