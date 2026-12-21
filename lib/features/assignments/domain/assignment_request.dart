enum AssignmentResponseStatus {
  pending,
  accepted,
  declined;

  static AssignmentResponseStatus parse(Object? value) {
    return switch (value) {
      'accepted' => AssignmentResponseStatus.accepted,
      'declined' => AssignmentResponseStatus.declined,
      _ => AssignmentResponseStatus.pending,
    };
  }

  String get wireValue => name;

  bool get isPending => this == AssignmentResponseStatus.pending;
}

class AssignmentRequest {
  const AssignmentRequest({
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventTime,
    required this.responsibilityId,
    required this.responsibilityName,
    required this.responseStatus,
    required this.createdAt,
    this.serviceId,
    this.serviceName,
    this.responsibilityDescription,
    this.responseAt,
    this.assignedByUserId,
    this.assignedByName,
  });

  final String eventId;
  final String eventTitle;
  final String eventDate;
  final String eventTime;
  final String? serviceId;
  final String? serviceName;
  final String responsibilityId;
  final String responsibilityName;
  final String? responsibilityDescription;
  final AssignmentResponseStatus responseStatus;
  final String? responseAt;
  final String createdAt;
  final String? assignedByUserId;
  final String? assignedByName;

  /// Stable identity for one member's assignment on an event.
  String get key => '$eventId:$responsibilityId';

  factory AssignmentRequest.fromJson(Map<String, dynamic> json) {
    return AssignmentRequest(
      eventId: _string(json['eventId']),
      eventTitle: _string(json['eventTitle']),
      eventDate: _string(json['eventDate']),
      eventTime: _string(json['eventTime']),
      serviceId: _nullableString(json['serviceId']),
      serviceName: _nullableString(json['serviceName']),
      responsibilityId: _string(json['responsibilityId']),
      responsibilityName: _string(json['responsibilityName']),
      responsibilityDescription: _nullableString(
        json['responsibilityDescription'],
      ),
      responseStatus: AssignmentResponseStatus.parse(json['responseStatus']),
      responseAt: _nullableString(json['responseAt']),
      createdAt: _string(json['createdAt']),
      assignedByUserId: _nullableString(json['assignedByUserId']),
      assignedByName: _nullableString(json['assignedByName']),
    );
  }

  AssignmentRequest copyWith({
    AssignmentResponseStatus? responseStatus,
    String? responseAt,
  }) {
    return AssignmentRequest(
      eventId: eventId,
      eventTitle: eventTitle,
      eventDate: eventDate,
      eventTime: eventTime,
      serviceId: serviceId,
      serviceName: serviceName,
      responsibilityId: responsibilityId,
      responsibilityName: responsibilityName,
      responsibilityDescription: responsibilityDescription,
      responseStatus: responseStatus ?? this.responseStatus,
      responseAt: responseAt ?? this.responseAt,
      createdAt: createdAt,
      assignedByUserId: assignedByUserId,
      assignedByName: assignedByName,
    );
  }

  static String _string(Object? value) => value?.toString() ?? '';

  static String? _nullableString(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}

enum AssignmentGroupStatus { pending, accepted, declined, mixed }

/// All responsibilities assigned to the member for one event, identified by
/// [eventId] rather than title or date.
class AssignmentEventGroup {
  const AssignmentEventGroup({
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventTime,
    required this.responsibilities,
    this.serviceId,
    this.serviceName,
  });

  final String eventId;
  final String eventTitle;
  final String eventDate;
  final String eventTime;
  final String? serviceId;
  final String? serviceName;
  final List<AssignmentRequest> responsibilities;

  String get key => eventId;

  List<AssignmentRequest> get pendingResponsibilities {
    return responsibilities
        .where((request) => request.responseStatus.isPending)
        .toList(growable: false);
  }

  bool get isPending => responsibilities.any(
    (request) => request.responseStatus.isPending,
  );

  bool get hasMixedStatuses {
    return responsibilities
            .map((request) => request.responseStatus)
            .toSet()
            .length >
        1;
  }

  AssignmentGroupStatus get overallStatus {
    if (responsibilities.isEmpty || isPending) {
      return AssignmentGroupStatus.pending;
    }
    final statuses = responsibilities
        .map((request) => request.responseStatus)
        .toSet();
    if (statuses.length > 1) return AssignmentGroupStatus.mixed;
    return statuses.first == AssignmentResponseStatus.accepted
        ? AssignmentGroupStatus.accepted
        : AssignmentGroupStatus.declined;
  }

  /// Latest response timestamp in the group, when at least one is answered.
  String? get responseAt {
    String? latest;
    for (final request in responsibilities) {
      final value = request.responseAt;
      if (value == null) continue;
      if (latest == null || value.compareTo(latest) > 0) latest = value;
    }
    return latest;
  }

  String? get assignedByName {
    final names = responsibilities
        .map((request) => request.assignedByName)
        .whereType<String>()
        .where((name) => name.isNotEmpty)
        .toSet();
    return names.length == 1 ? names.first : null;
  }

  bool get hasMultipleAssigners {
    final names = responsibilities
        .map((request) => request.assignedByName)
        .whereType<String>()
        .where((name) => name.isNotEmpty)
        .toSet();
    return names.length > 1;
  }
}

List<AssignmentEventGroup> _groupByEvent(
  Iterable<AssignmentRequest> requests,
) {
  final byEvent = <String, List<AssignmentRequest>>{};
  for (final request in requests) {
    byEvent.putIfAbsent(request.eventId, () => []).add(request);
  }

  final groups = <AssignmentEventGroup>[];
  for (final entry in byEvent.entries) {
    final seenResponsibilities = <String>{};
    final unique = <AssignmentRequest>[];
    for (final request in entry.value) {
      if (seenResponsibilities.add(request.responsibilityId)) {
        unique.add(request);
      }
    }
    if (unique.isEmpty) continue;
    final first = unique.first;
    groups.add(
      AssignmentEventGroup(
        eventId: entry.key,
        eventTitle: first.eventTitle,
        eventDate: first.eventDate,
        eventTime: first.eventTime,
        serviceId: first.serviceId ??
            _firstNonNull(unique.map((request) => request.serviceId)),
        serviceName: first.serviceName ??
            _firstNonNull(unique.map((request) => request.serviceName)),
        responsibilities: List.unmodifiable(unique),
      ),
    );
  }
  return groups;
}

String? _firstNonNull(Iterable<String?> values) {
  for (final value in values) {
    if (value != null && value.isNotEmpty) return value;
  }
  return null;
}

/// Groups every request by event, ordered by event date and time.
List<AssignmentEventGroup> groupAssignmentRequests(
  Iterable<AssignmentRequest> requests,
) {
  final groups = _groupByEvent(requests);
  groups.sort((a, b) {
    final left = '${a.eventDate} ${a.eventTime}';
    final right = '${b.eventDate} ${b.eventTime}';
    final byTime = left.compareTo(right);
    return byTime != 0 ? byTime : a.eventId.compareTo(b.eventId);
  });
  return groups;
}

/// Groups with at least one pending responsibility, ordered by event date.
List<AssignmentEventGroup> pendingAssignmentEventGroups(
  Iterable<AssignmentRequest> requests,
) {
  final groups = _groupByEvent(requests)
      .where((group) => group.isPending)
      .toList();
  groups.sort((a, b) {
    final left = '${a.eventDate} ${a.eventTime}';
    final right = '${b.eventDate} ${b.eventTime}';
    final byTime = left.compareTo(right);
    return byTime != 0 ? byTime : a.eventId.compareTo(b.eventId);
  });
  return groups;
}

/// Fully answered groups, newest response first.
List<AssignmentEventGroup> assignmentEventHistory(
  Iterable<AssignmentRequest> requests,
) {
  final groups = _groupByEvent(requests)
      .where((group) => !group.isPending)
      .toList();
  groups.sort((a, b) {
    final left = a.responseAt ?? '';
    final right = b.responseAt ?? '';
    final byResponse = right.compareTo(left);
    return byResponse != 0 ? byResponse : a.eventId.compareTo(b.eventId);
  });
  return groups;
}

/// Pending requests first, ordered by when the event happens.
List<AssignmentRequest> pendingAssignmentRequests(
  Iterable<AssignmentRequest> requests,
) {
  final pending = requests
      .where((request) => request.responseStatus.isPending)
      .toList();
  pending.sort((a, b) {
    final left = '${a.eventDate} ${a.eventTime}';
    final right = '${b.eventDate} ${b.eventTime}';
    return left.compareTo(right);
  });
  return pending;
}

/// Answered requests, newest response first.
List<AssignmentRequest> assignmentRequestHistory(
  Iterable<AssignmentRequest> requests,
) {
  final history = requests
      .where((request) => !request.responseStatus.isPending)
      .toList();
  history.sort((a, b) {
    final left = a.responseAt ?? a.createdAt;
    final right = b.responseAt ?? b.createdAt;
    return right.compareTo(left);
  });
  return history;
}
