import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../notifications/domain/notification_route.dart';
import '../domain/assignment_request.dart';
import '../domain/assignment_requests_controller.dart';

Future<void> submitAssignmentGroupResponse(
  BuildContext context,
  WidgetRef ref,
  AssignmentEventGroup group,
  AssignmentResponseStatus responseStatus,
) async {
  final l10n = AppLocalizations.of(context);
  final controller = ref.read(assignmentRequestsControllerProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final pendingCount = group.pendingResponsibilities.length;

  void showDetailSnack(String message) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          88 + MediaQuery.paddingOf(context).bottom,
        ),
      ),
    );
  }

  final AssignmentGroupResponseResult? result;
  try {
    result = await controller.respondGroup(group, responseStatus);
  } catch (_) {
    if (!context.mounted) return;
    showDetailSnack(l10n.agendaRequestsRespondError);
    return;
  }
  if (!context.mounted || result == null) return;

  if (!result.hasError) {
    unawaited(controller.load(silent: true));
    unawaited(ref.read(syncControllerProvider.notifier).syncAll());
    final message = responseStatus == AssignmentResponseStatus.accepted
        ? (pendingCount == 1
              ? l10n.agendaRequestAcceptedNotice
              : l10n.agendaRequestsGroupAcceptedNotice)
        : (pendingCount == 1
              ? l10n.agendaRequestDeclinedNotice
              : l10n.agendaRequestsGroupDeclinedNotice);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
    router.go(kAssignmentRequestsLocation);
    return;
  }

  final error = result.error;
  await controller.load(silent: true);
  if (!context.mounted) return;

  if (error is ApiException && error.statusCode == 409) {
    final hasPending = ref
        .read(assignmentRequestsControllerProvider)
        .requests
        .any(
          (request) =>
              request.eventId == group.eventId &&
              request.responseStatus.isPending,
        );
    if (!hasPending) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.agendaRequestsConflict)),
      );
      router.go(kAssignmentRequestsLocation);
      return;
    }
    showDetailSnack(l10n.agendaRequestsConflict);
    return;
  }

  final message = result.answeredCount > 0
      ? l10n.agendaRequestsPartialError
      : error is ApiException && error.isNetworkError
      ? l10n.commonErrorDesc
      : l10n.agendaRequestsRespondError;
  showDetailSnack(message);
}
