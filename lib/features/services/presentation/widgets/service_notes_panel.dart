import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/design/illustrations.dart';
import '../../../../app/settings_controller.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/domain/auth_controller.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/hosanna_refresh_indicator.dart';
import '../../data/service_notes_watch.dart';
import '../../domain/service_note.dart';
import '../../domain/service_note_suggestions.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Team notes feed for a service (optionally filtered to one element).
///
/// Backed by [serviceNotesWatchProvider]: Firestore note pings plus a slow
/// REST poll fallback while the service screen is open.
///
/// When [elementId] is set and [includeServiceWideSection] is true, the panel
/// shows item notes on top and whole-service notes underneath.
class ServiceNotesPanel extends ConsumerStatefulWidget {
  const ServiceNotesPanel({
    super.key,
    required this.serviceId,
    this.elementId,
    this.elementType,
    this.elementLabels = const {},
    this.serviceScope = false,
    this.includeServiceWideSection = false,
    this.embedded = false,
    this.title,
    this.markReadWhenBuilt = true,
    this.suggestionContext,
  });

  final String serviceId;
  final String? elementId;

  /// Type of the focused / ambient element (`song`, `message`, …).
  final String? elementType;

  /// `elementId → display name` for labeling notes in the global feed.
  final Map<String, String> elementLabels;
  final bool serviceScope;

  /// When true with a non-null [elementId], also show service-wide notes below.
  final bool includeServiceWideSection;

  /// When true, omits the outer title chrome (useful inside a tab).
  final bool embedded;
  final String? title;

  /// Clear the unread badge while this panel is the active surface.
  final bool markReadWhenBuilt;

  /// Optional override; otherwise derived from settings + [elementType].
  final NoteSuggestionContext? suggestionContext;

  @override
  ConsumerState<ServiceNotesPanel> createState() => _ServiceNotesPanelState();
}

class _ServiceNotesPanelState extends ConsumerState<ServiceNotesPanel> {
  late String? _composeElementId;

  String get serviceId => widget.serviceId;
  String? get elementId => widget.elementId;
  String? get elementType => widget.elementType;
  Map<String, String> get elementLabels => widget.elementLabels;
  bool get serviceScope => widget.serviceScope;
  bool get embedded => widget.embedded;
  String? get title => widget.title;
  bool get markReadWhenBuilt => widget.markReadWhenBuilt;
  NoteSuggestionContext? get suggestionContext => widget.suggestionContext;

  bool get _dualSections =>
      widget.includeServiceWideSection && elementId != null && !serviceScope;

  @override
  void initState() {
    super.initState();
    _composeElementId = elementId;
  }

  NoteSuggestionContext _resolveSuggestions(
    WidgetRef ref, {
    required NoteSuggestionScope scope,
  }) {
    if (suggestionContext != null && scope == NoteSuggestionScope.element) {
      return suggestionContext!;
    }
    final musicianMode = ref.watch(settingsControllerProvider).musicianMode;
    return NoteSuggestionContext(
      musicianMode: musicianMode,
      elementType: elementType,
      scope: scope,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final watch = ref.watch(serviceNotesWatchProvider(serviceId));
    final userId = ref.watch(authSessionProvider)?.user.id;
    final elementSuggestions = _resolveSuggestions(
      ref,
      scope: elementId != null
          ? NoteSuggestionScope.element
          : NoteSuggestionScope.service,
    );
    final serviceSuggestions = _resolveSuggestions(
      ref,
      scope: NoteSuggestionScope.service,
    );

    if (markReadWhenBuilt && watch.unreadCount > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(serviceNotesWatchProvider(serviceId).notifier).markAllRead();
      });
    }

    final elementNotes = _filterNotes(
      watch.notes,
      elementId: elementId,
      serviceScope: serviceScope,
    );
    final serviceNotes = _dualSections
        ? _filterNotes(watch.notes, serviceScope: true)
        : const <ServiceNote>[];

    Widget body;
    if (watch.isLoading && watch.notes.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (watch.error != null && watch.notes.isEmpty) {
      body = _NotesError(
        error: watch.error!,
        onRetry: () =>
            ref.read(serviceNotesWatchProvider(serviceId).notifier).refresh(),
      );
    } else if (_dualSections) {
      body = HosannaRefreshIndicator(
        onRefresh: () =>
            ref.read(serviceNotesWatchProvider(serviceId).notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          children: [
            _NotesSectionHeader(
              title: title ?? l10n.servicesItemNotes,
              selected: _composeElementId == elementId,
              onSelect: () => setState(() => _composeElementId = elementId),
            ),
            if (elementNotes.isEmpty)
              _NotesEmptyInline(l10n: l10n)
            else
              for (var i = 0; i < elementNotes.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _noteCardFor(
                  context,
                  ref,
                  note: elementNotes[i],
                  userId: userId,
                  suggestions: elementSuggestions,
                  composeElementId: elementId,
                ),
              ],
            const SizedBox(height: 24),
            _NotesSectionHeader(
              title: l10n.servicesNotesServiceSection,
              subtitle: l10n.servicesNotesServiceSectionDesc,
              selected: _composeElementId == null,
              onSelect: () => setState(() => _composeElementId = null),
            ),
            if (serviceNotes.isEmpty)
              _NotesEmptyInline(l10n: l10n)
            else
              for (var i = 0; i < serviceNotes.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _noteCardFor(
                  context,
                  ref,
                  note: serviceNotes[i],
                  userId: userId,
                  suggestions: serviceSuggestions,
                  composeElementId: null,
                ),
              ],
          ],
        ),
      );
    } else if (elementNotes.isEmpty) {
      body = HosannaRefreshIndicator(
        onRefresh: () =>
            ref.read(serviceNotesWatchProvider(serviceId).notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.35,
              child: EmptyState(
                illustrationAsset: HosannaIllustrations.emptyNotes,
                title: l10n.servicesNotesEmpty,
                description: l10n.servicesNotesEmptyDesc,
              ),
            ),
          ],
        ),
      );
    } else {
      body = HosannaRefreshIndicator(
        onRefresh: () =>
            ref.read(serviceNotesWatchProvider(serviceId).notifier).refresh(),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          itemCount: elementNotes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final note = elementNotes[index];
            return _noteCardFor(
              context,
              ref,
              note: note,
              userId: userId,
              suggestions: elementSuggestions,
              composeElementId: elementId,
              elementLabel: elementId == null && !serviceScope
                  ? _labelForNote(l10n, note)
                  : null,
            );
          },
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if ((!embedded || title != null) && !_dualSections)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text(
              title ?? l10n.servicesTeamNotes,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        if (watch.stale)
          Material(
            color: theme.colorScheme.errorContainer,
            child: InkWell(
              onTap: () => ref
                  .read(serviceNotesWatchProvider(serviceId).notifier)
                  .refresh(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.cloudOff,
                      size: 18,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.servicesNotesStale,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      l10n.servicesNotesStaleRetry,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: body),
        _InlineNoteComposer(
          suggestions: _composeElementId == null
              ? serviceSuggestions
              : elementSuggestions,
          onSend: _sendInline,
        ),
      ],
    );
  }

  Future<bool> _sendInline(String body, bool isPrivate) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(serviceNotesWatchProvider(serviceId).notifier)
          .add(body: body, elementId: _composeElementId, isPrivate: isPrivate);
      return true;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_friendlyError(l10n, error))));
      }
      return false;
    }
  }

  Widget _noteCardFor(
    BuildContext context,
    WidgetRef ref, {
    required ServiceNote note,
    required String? userId,
    required NoteSuggestionContext suggestions,
    required String? composeElementId,
    String? elementLabel,
  }) {
    return _NoteCard(
      note: note,
      isMine: note.isAuthoredBy(userId),
      elementLabel: elementLabel,
      onEdit: note.isAuthoredBy(userId)
          ? () => _openComposer(
              context,
              ref,
              existing: note,
              composeElementId: composeElementId,
              suggestions: suggestions,
            )
          : null,
      onDelete: note.isAuthoredBy(userId)
          ? () => _confirmDelete(context, ref, note)
          : null,
    );
  }

  List<ServiceNote> _filterNotes(
    List<ServiceNote> notes, {
    String? elementId,
    bool serviceScope = false,
  }) {
    Iterable<ServiceNote> filtered = notes;
    if (serviceScope) {
      filtered = notes.where((n) => n.elementId == null);
    } else if (elementId != null) {
      filtered = notes.where((n) => n.elementId == elementId);
    }
    final list = filtered.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  String _labelForNote(AppLocalizations l10n, ServiceNote note) {
    final id = note.elementId;
    if (id == null) return l10n.servicesGeneralNotes;
    final named = elementLabels[id]?.trim();
    if (named != null && named.isNotEmpty) return named;
    return l10n.servicesItemNotes;
  }

  Future<void> _openComposer(
    BuildContext context,
    WidgetRef ref, {
    ServiceNote? existing,
    String? composeElementId,
    required NoteSuggestionContext suggestions,
  }) async {
    final result = await showModalBottomSheet<_NoteDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _NoteComposerSheet(
        initialBody: existing?.body ?? '',
        initialPrivate: existing?.isPrivate ?? false,
        isEditing: existing != null,
        suggestionContext: suggestions,
      ),
    );
    if (result == null || !context.mounted) return;

    final notifier = ref.read(serviceNotesWatchProvider(serviceId).notifier);
    final l10n = AppLocalizations.of(context);
    try {
      if (existing == null) {
        await notifier.add(
          body: result.body,
          elementId: composeElementId,
          isPrivate: result.isPrivate,
        );
      } else {
        await notifier.edit(
          noteId: existing.id,
          body: result.body,
          isPrivate: result.isPrivate,
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_friendlyError(l10n, e))));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ServiceNote note,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.servicesNotesDeleteTitle),
        content: Text(l10n.servicesNotesDeleteDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.servicesNotesDelete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref
          .read(serviceNotesWatchProvider(serviceId).notifier)
          .remove(note.id);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_friendlyError(l10n, e))));
    }
  }
}

class _NotesSectionHeader extends StatelessWidget {
  const _NotesSectionHeader({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onSelect,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          ChoiceChip(
            selected: selected,
            onSelected: (_) => onSelect(),
            label: Text(
              selected
                  ? AppLocalizations.of(context)
                        .servicesNotesDestinationSelected
                  : AppLocalizations.of(context).servicesNotesDestinationSelect,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesEmptyInline extends StatelessWidget {
  const _NotesEmptyInline({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        l10n.servicesNotesEmpty,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _InlineNoteComposer extends StatefulWidget {
  const _InlineNoteComposer({required this.suggestions, required this.onSend});

  final NoteSuggestionContext suggestions;
  final Future<bool> Function(String body, bool isPrivate) onSend;

  @override
  State<_InlineNoteComposer> createState() => _InlineNoteComposerState();
}

class _InlineNoteComposerState extends State<_InlineNoteComposer> {
  late final TextEditingController _controller;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send({bool isPrivate = false, String? body}) async {
    final trimmed = (body ?? _controller.text).trim();
    if (trimmed.isEmpty || trimmed.length > 10000 || _sending) return;
    setState(() => _sending = true);
    final sent = await widget.onSend(trimmed, isPrivate);
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (sent) _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final suggestionLabels = [
      for (final id in selectNoteSuggestionIds(widget.suggestions))
        if (labelForNoteSuggestion(l10n, id) case final label?) (id, label),
    ];
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final canSend = !_sending && _controller.text.trim().isNotEmpty;
    return Material(
      color: theme.colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (suggestionLabels.isNotEmpty) ...[
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: suggestionLabels.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = suggestionLabels[index].$2;
                    return _SuggestionChip(
                      label: label,
                      enabled: !_sending,
                      onTap: () => _send(body: label),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 10000,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.servicesNotesHint,
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _SendNoteButton(
                  enabled: canSend,
                  onTap: () => _send(),
                  onLongPress: () => _send(isPrivate: true),
                  tooltip: l10n.servicesNotesAdd,
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 4),
                child: Text(
                  l10n.servicesNotesLongPressPrivate,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SendNoteButton extends StatelessWidget {
  const _SendNoteButton({
    required this.enabled,
    required this.onTap,
    required this.onLongPress,
    required this.tooltip,
  });

  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: enabled
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled ? onTap : null,
            onLongPress: enabled ? onLongPress : null,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                LucideIcons.send,
                color: enabled
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the notes panel as a modal sheet (used from musician mode).
///
/// When [elementId] is set, item notes are listed with a service-wide section
/// underneath. Omit [elementId] for the unfiltered team feed.
Future<void> showServiceNotesSheet(
  BuildContext context, {
  required String serviceId,
  String? elementId,
  String? elementType,
  Map<String, String> elementLabels = const {},
  NoteSuggestionContext? suggestionContext,
  String? title,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) {
      final height = MediaQuery.sizeOf(context).height * 0.85;
      final l10n = AppLocalizations.of(context);
      final resolvedTitle =
          title ??
          (elementId != null
              ? (elementLabels[elementId]?.trim().isNotEmpty == true
                    ? elementLabels[elementId]!.trim()
                    : l10n.servicesItemNotes)
              : l10n.servicesTeamNotes);
      return SizedBox(
        height: height,
        child: Scaffold(
          body: ServiceNotesPanel(
            serviceId: serviceId,
            elementId: elementId,
            elementType: elementType,
            elementLabels: elementLabels,
            includeServiceWideSection: elementId != null,
            suggestionContext: suggestionContext,
            title: resolvedTitle,
          ),
        ),
      );
    },
  );
}

/// Listens for newly arrived remote notes and shows a floating snackbar.
class ServiceNotesIncomingListener extends ConsumerWidget {
  const ServiceNotesIncomingListener({
    super.key,
    required this.serviceId,
    required this.child,
    this.onOpenNotes,
    this.suppressToast = false,
  });

  final String serviceId;
  final Widget child;
  final VoidCallback? onOpenNotes;

  /// When true (e.g. Notes tab visible), still refresh but skip the banner.
  final bool suppressToast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(serviceNotesWatchProvider(serviceId), (previous, next) {
      if (previous == null) return;
      if (next.incomingTicket == previous.incomingTicket) return;
      final note = next.lastIncoming;
      if (note == null) return;

      final notifier = ref.read(serviceNotesWatchProvider(serviceId).notifier);
      if (suppressToast) {
        notifier
          ..consumeIncoming()
          ..markAllRead();
        return;
      }

      final l10n = AppLocalizations.of(context);
      final author = note.author?.name.trim();
      final who = (author == null || author.isEmpty)
          ? l10n.servicesNotesSomeone
          : author;
      final preview = note.body.trim();
      final body = preview.length > 80
          ? '${preview.substring(0, 80)}…'
          : preview;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        notifier.consumeIncoming();
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 5),
              content: Text('$who: $body'),
              action: onOpenNotes == null
                  ? null
                  : SnackBarAction(
                      label: l10n.servicesNotes,
                      onPressed: onOpenNotes!,
                    ),
            ),
          );
      });
    });

    // Keep the watcher alive while this subtree is mounted.
    ref.watch(serviceNotesWatchProvider(serviceId));
    return child;
  }
}

/// Badge bubble for the Notes icon / tab.
class NotesUnreadBadge extends ConsumerWidget {
  const NotesUnreadBadge({
    super.key,
    required this.serviceId,
    required this.child,
  });

  final String serviceId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      serviceNotesWatchProvider(serviceId).select((s) => s.unreadCount),
    );
    if (count <= 0) return child;
    return Badge(label: Text(count > 99 ? '99+' : '$count'), child: child);
  }
}

class _NoteDraft {
  const _NoteDraft({required this.body, required this.isPrivate});
  final String body;
  final bool isPrivate;
}

class _NoteComposerSheet extends StatefulWidget {
  const _NoteComposerSheet({
    required this.initialBody,
    required this.initialPrivate,
    required this.isEditing,
    required this.suggestionContext,
  });

  final String initialBody;
  final bool initialPrivate;
  final bool isEditing;
  final NoteSuggestionContext suggestionContext;

  @override
  State<_NoteComposerSheet> createState() => _NoteComposerSheetState();
}

class _NoteComposerSheetState extends State<_NoteComposerSheet> {
  late final TextEditingController _controller;
  late bool _isPrivate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialBody);
    _isPrivate = widget.initialPrivate;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(String body, {bool isPrivate = false}) {
    final trimmed = body.trim();
    if (trimmed.isEmpty || trimmed.length > 10000 || _submitting) return;
    setState(() => _submitting = true);
    Navigator.pop(context, _NoteDraft(body: trimmed, isPrivate: isPrivate));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final trimmed = _controller.text.trim();
    final canSave =
        trimmed.isNotEmpty && trimmed.length <= 10000 && !_submitting;

    final suggestionIds = widget.isEditing
        ? const <String>[]
        : selectNoteSuggestionIds(widget.suggestionContext);
    final suggestionLabels = <(String, String)>[];
    for (final id in suggestionIds) {
      final label = labelForNoteSuggestion(l10n, id);
      if (label != null) suggestionLabels.add((id, label));
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(0, 0, 0, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              widget.isEditing ? l10n.servicesNotesEdit : l10n.servicesNotesAdd,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (suggestionLabels.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                l10n.servicesNotesQuickSend,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: suggestionLabels.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final label = suggestionLabels[index].$2;
                  return _SuggestionChip(
                    label: label,
                    enabled: !_submitting,
                    onTap: () => _send(label),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLines: 5,
                  maxLength: 10000,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.servicesNotesHint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.servicesNotesPrivate),
                  subtitle: Text(l10n.servicesNotesPrivateDesc),
                  value: _isPrivate,
                  onChanged: _submitting
                      ? null
                      : (v) => setState(() => _isPrivate = v),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: canSave
                      ? () => _send(trimmed, isPrivate: _isPrivate)
                      : null,
                  child: Text(
                    widget.isEditing ? l10n.commonSave : l10n.servicesNotesAdd,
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

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: enabled
                  ? colors.onSurface
                  : colors.onSurface.withValues(alpha: 0.38),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.isMine,
    this.elementLabel,
    this.onEdit,
    this.onDelete,
  });

  final ServiceNote note;
  final bool isMine;
  final String? elementLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toString())
        .format(note.createdAt.toLocal());
    final author = note.author?.name.trim();
    final authorLabel = (author == null || author.isEmpty) ? '—' : '— $author';

    return Material(
      color: theme.colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onLongPress: isMine ? () => _showActions(context) : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    LucideIcons.clock,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    time,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (note.isPrivate) ...[
                    const SizedBox(width: 8),
                    Icon(
                      LucideIcons.lock,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                  const Spacer(),
                  if (elementLabel != null) ...[
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondaryContainer
                              .withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          elementLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (isMine) const SizedBox(width: 4),
                  ],
                  if (isMine)
                    Icon(
                      LucideIcons.moreHorizontal,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                note.body,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
              ),
              const SizedBox(height: 10),
              Text(
                authorLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.pencil),
              title: Text(l10n.servicesNotesEdit),
              onTap: () {
                Navigator.pop(context);
                onEdit?.call();
              },
            ),
            ListTile(
              leading: Icon(
                LucideIcons.trash2,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(l10n.servicesNotesDelete),
              onTap: () {
                Navigator.pop(context);
                onDelete?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NotesError extends StatelessWidget {
  const _NotesError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyState(
      illustrationAsset: HosannaIllustrations.stateError,
      title: l10n.commonError,
      description: _friendlyError(l10n, error),
      primaryLabel: l10n.commonRetry,
      primaryIcon: LucideIcons.refreshCw,
      onPrimary: onRetry,
    );
  }
}

String _friendlyError(AppLocalizations l10n, Object error) {
  if (error is ApiException) {
    return switch (error.code) {
      'SUBSCRIPTION_REQUIRED' => l10n.servicesNotesSubscriptionRequired,
      'FORBIDDEN' => l10n.servicesNotesForbidden,
      'UNAUTHORIZED' => l10n.servicesNotesUnauthorized,
      'SERVICE_NOT_FOUND' => l10n.servicesNotFound,
      'NOTE_NOT_FOUND' => l10n.servicesNotesNotFound,
      'ELEMENT_NOT_FOUND' => l10n.servicesNotesElementNotFound,
      _ => error.message,
    };
  }
  return l10n.commonErrorDesc;
}
