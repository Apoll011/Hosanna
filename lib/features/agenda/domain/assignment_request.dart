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
