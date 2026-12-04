import '../../../core/db/database.dart';

class AgendaResponsibilityDefinition {
  const AgendaResponsibilityDefinition({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.sortOrder,
    required this.teamIds,
    required this.memberIds,
    required this.strategy,
    required this.strategyConfig,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.instructions,
    this.archivedAt,
  });

  final String id;
  final String label;
  final String icon;
  final String color;
  final String? description;
  final String? instructions;
  final int sortOrder;
  final List<String> teamIds;
  final List<String> memberIds;
  final String strategy;
  final Map<String, dynamic> strategyConfig;
  final String? archivedAt;
  final String createdAt;
  final String updatedAt;

  factory AgendaResponsibilityDefinition.fromRow(
    ResponsibilityDefinitionRow row,
  ) => AgendaResponsibilityDefinition(
    id: row.id,
    label: row.label,
    icon: row.icon,
    color: row.color,
    description: row.description,
    instructions: row.instructions,
    sortOrder: row.sortOrder,
    teamIds: row.teamIds,
    memberIds: row.memberIds,
    strategy: row.strategy,
    strategyConfig: row.strategyConfig is Map
        ? Map<String, dynamic>.from(row.strategyConfig as Map)
        : const {},
    archivedAt: row.archivedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

class AgendaResponsibilityAssignee {
  const AgendaResponsibilityAssignee.member({
    required this.memberId,
    this.notified = false,
  }) : type = 'member',
       name = null;

  const AgendaResponsibilityAssignee.external({
    required this.name,
    this.notified = false,
  }) : type = 'external',
       memberId = null;

  final String type;
  final String? memberId;
  final String? name;
  final bool notified;
}

class AgendaResponsibility {
  const AgendaResponsibility({
    required this.id,
    required this.definitionId,
    required this.assignees,
    required this.source,
    required this.status,
  });

  final String id;
  final String definitionId;
  final List<AgendaResponsibilityAssignee> assignees;
  final String source;
  final String status;

  static List<AgendaResponsibility> parse(Object? raw) {
    if (raw is! List) return const [];
    final assignments = <AgendaResponsibility>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final definitionId = map['definitionId'];
      if (definitionId is! String || definitionId.isEmpty) continue;
      final assignees = <AgendaResponsibilityAssignee>[];
      final rawAssignees = map['assignees'];
      if (rawAssignees is List) {
        for (final rawAssignee in rawAssignees) {
          if (rawAssignee is! Map) continue;
          final assignee = Map<String, dynamic>.from(rawAssignee);
          if (assignee['type'] == 'member' &&
              assignee['memberId'] is String &&
              (assignee['memberId'] as String).isNotEmpty) {
            assignees.add(
              AgendaResponsibilityAssignee.member(
                memberId: assignee['memberId'] as String,
                notified: assignee['notified'] == true,
              ),
            );
          } else if (assignee['type'] == 'external' &&
              assignee['name'] is String &&
              (assignee['name'] as String).trim().isNotEmpty) {
            assignees.add(
              AgendaResponsibilityAssignee.external(
                name: (assignee['name'] as String).trim(),
                notified: assignee['notified'] == true,
              ),
            );
          }
        }
      }
      assignments.add(
        AgendaResponsibility(
          id: (map['id'] as String?) ?? '',
          definitionId: definitionId,
          assignees: assignees,
          source: (map['source'] as String?) ?? 'manual',
          status: (map['status'] as String?) ?? 'pending',
        ),
      );
    }
    return assignments;
  }
}

/// Formats an end clock from start `HH:mm` + duration minutes.
String? agendaEndTime(String start, int durationMinutes) {
  if (durationMinutes <= 0) return null;
  final parts = start.split(':');
  if (parts.length < 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  final total = h * 60 + m + durationMinutes;
  final eh = (total ~/ 60) % 24;
  final em = total % 60;
  return '${eh.toString().padLeft(2, '0')}:${em.toString().padLeft(2, '0')}';
}

String agendaDayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
