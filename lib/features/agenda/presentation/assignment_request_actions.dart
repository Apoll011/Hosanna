import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/assignment_request.dart';
import '../domain/assignment_requests_controller.dart';

Future<void> submitAssignmentResponse(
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
    await controller.load(silent: true);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.agendaRequestsRespondError)));
  }
}
