import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/nav_branches.dart';
import '../../../app/settings_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'assignment_request_detail.dart';
import 'assignment_requests_tab.dart';

class AssignmentRequestsPage extends ConsumerWidget {
  const AssignmentRequestsPage({
    super.key,
    this.focusEventId,
    this.focusResponsibilityId,
  });

  final String? focusEventId;
  final String? focusResponsibilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final eventId = focusEventId?.trim() ?? '';
    final responsibilityId = focusResponsibilityId?.trim() ?? '';
    final isDetail = eventId.isNotEmpty && responsibilityId.isNotEmpty;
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
        title: Text(
          isDetail ? l10n.agendaRequestTitle : l10n.agendaRequestsTitle,
        ),
      ),
      body: isDetail
          ? AssignmentRequestDetail(
              eventId: eventId,
              responsibilityId: responsibilityId,
            )
          : AssignmentRequestsTab(
              focusEventId: focusEventId,
              focusResponsibilityId: focusResponsibilityId,
            ),
    );
  }
}
