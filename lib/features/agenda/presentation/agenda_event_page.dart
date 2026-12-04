import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/design/illustrations.dart';
import '../../../app/shell_leading_button.dart';
import '../../../core/db/database.dart';
import '../../auth/domain/auth_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../services/data/service_repository.dart';
import '../data/agenda_repository.dart';
import '../domain/agenda_models.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Full event details — mirrors the Studio agenda sidebar fields.
class AgendaEventPage extends ConsumerWidget {
  const AgendaEventPage({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final eventAsync = ref.watch(agendaEventByIdProvider(eventId));

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 104,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ShellLeadingButton(),
            IconButton(
              icon: const BackButtonIcon(),
              tooltip: l10n.commonBack,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/agenda');
                }
              },
            ),
          ],
        ),
        title: Text(l10n.agendaEventDetails),
      ),
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorState(
          illustrationAsset: HosannaIllustrations.stateError,
          title: l10n.commonError,
          description: l10n.commonErrorDesc,
        ),
        data: (event) {
          if (event == null || event.isDeleted) {
            return EmptyState(
              illustrationAsset: HosannaIllustrations.emptyAgenda,
              title: l10n.agendaEventNotFound,
              description: l10n.agendaEventNotFoundBody,
            );
          }
          return _EventBody(event: event);
        },
      ),
    );
  }
}

class _EventBody extends ConsumerWidget {
  const _EventBody({required this.event});

  final AgendaEventRow event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final date = DateTime.tryParse(event.date);
    final dateLabel = date == null
        ? event.date
        : DateFormat.yMMMMEEEEd(locale).format(date);
    final end = agendaEndTime(event.time, event.durationMinutes);
    final timeLabel = end == null ? event.time : '${event.time} – $end';
    final responsibilities = AgendaResponsibility.parse(event.responsibilities);
    final definitions =
        ref.watch(agendaResponsibilityDefinitionsProvider).valueOrNull ??
        const <AgendaResponsibilityDefinition>[];
    final organization = ref.watch(authControllerProvider).organization;
    final Map<String, String> memberNames = {
      for (final member in organization?.members ?? const [])
        member.id: member.name,
    };

    final linkedId = event.linkedServiceId;
    final linkedAsync = linkedId == null || linkedId.isEmpty
        ? null
        : ref.watch(serviceByIdProvider(linkedId));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          event.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              avatar: Icon(
                LucideIcons.layoutGrid,
                size: 16,
                color: scheme.primary,
              ),
              label: Text(event.type),
              visualDensity: VisualDensity.compact,
              side: BorderSide(color: scheme.outline.withValues(alpha: 0.2)),
            ),
            if (event.durationMinutes > 0)
              Chip(
                avatar: Icon(
                  LucideIcons.timer,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                label: Text(l10n.agendaMinutes(event.durationMinutes)),
                visualDensity: VisualDensity.compact,
                side: BorderSide(color: scheme.outline.withValues(alpha: 0.2)),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _InfoCard(
          children: [
            _InfoRow(
              icon: LucideIcons.calendar,
              label: l10n.agendaFieldDate,
              value: dateLabel,
            ),
            _InfoRow(
              icon: LucideIcons.clock,
              label: l10n.agendaFieldTime,
              value: timeLabel,
            ),
            if (event.location != null && event.location!.isNotEmpty)
              _InfoRow(
                icon: LucideIcons.mapPin,
                label: l10n.agendaFieldLocation,
                value: event.location!,
              ),
          ],
        ),
        if (linkedId != null && linkedId.isNotEmpty) ...[
          const SizedBox(height: 12),
          _LinkedServiceTile(
            serviceAsync: linkedAsync!,
            onOpen: (id) => context.push('/services/$id'),
          ),
        ],
        if (event.notes != null && event.notes!.trim().isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.agendaFieldNotes,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              event.notes!.trim(),
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
          ),
        ],
        if (responsibilities.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            l10n.agendaFieldResponsibilities,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...responsibilities.map(
            (r) => _ResponsibilityCard(
              responsibility: r,
              definition: definitions
                  .where((definition) => definition.id == r.definitionId)
                  .firstOrNull,
              memberNames: memberNames,
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkedServiceTile extends StatelessWidget {
  const _LinkedServiceTile({required this.serviceAsync, required this.onOpen});

  final AsyncValue<ServiceRow?> serviceAsync;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();

    return serviceAsync.when(
      loading: () => const LinearProgressIndicator(minHeight: 2),
      error: (_, _) => const SizedBox.shrink(),
      data: (service) {
        if (service == null || service.isDeleted) {
          return const SizedBox.shrink();
        }
        final date = DateTime.tryParse(service.date);
        final dateLabel = date == null
            ? service.date
            : DateFormat.yMMMd(locale).format(date);
        return Material(
          color: scheme.primaryContainer.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onOpen(service.id),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
              child: Row(
                children: [
                  Icon(LucideIcons.music, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.agendaLinkedService,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          service.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          dateLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(LucideIcons.externalLink, color: scheme.primary),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ResponsibilityCard extends StatelessWidget {
  const _ResponsibilityCard({
    required this.responsibility,
    required this.definition,
    required this.memberNames,
  });

  final AgendaResponsibility responsibility;
  final AgendaResponsibilityDefinition? definition;
  final Map<String, String> memberNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final roleLabel = definition?.label ?? l10n.agendaFieldResponsibilities;
    final assignees = responsibility.assignees;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _iconFor(definition?.icon),
                    size: 18,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    roleLabel.isEmpty
                        ? l10n.agendaFieldResponsibilities
                        : roleLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (definition?.archivedAt != null)
                  Chip(
                    label: Text(l10n.agendaResponsibilityArchived),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.agendaResponsibilityStatus(
                _statusLabel(l10n, responsibility.status),
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (responsibility.source.startsWith('auto:')) ...[
              const SizedBox(height: 6),
              Text(
                l10n.agendaAutoSuggestion,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
            const SizedBox(height: 10),
            if (assignees.isEmpty)
              Text(
                definition != null && definition!.teamIds.isNotEmpty
                    ? l10n.agendaTeamAccountableNoPerson
                    : l10n.agendaUnassigned,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              ...assignees.map((assignee) {
                final name = assignee.type == 'external'
                    ? assignee.name!
                    : memberNames[assignee.memberId] ??
                          assignee.memberId ??
                          l10n.agendaUnknownPerson;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: scheme.primary.withValues(alpha: 0.12),
                        child: Text(
                          _initials(name),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0]).join().toUpperCase();
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'accepted' => l10n.agendaAssignmentAccepted,
    'declined' => l10n.agendaAssignmentDeclined,
    _ => l10n.agendaAssignmentPending,
  };

  IconData _iconFor(String? iconKey) {
    return switch (iconKey) {
      'mic' => LucideIcons.mic,
      'music' => LucideIcons.music,
      'volume' => LucideIcons.volume2,
      'light' => LucideIcons.lightbulb,
      'monitor' => LucideIcons.monitor,
      'book' => LucideIcons.bookOpen,
      'heart' => LucideIcons.heart,
      _ => LucideIcons.badge,
    };
  }
}
