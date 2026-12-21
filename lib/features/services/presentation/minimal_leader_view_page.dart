import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/design/illustrations.dart';
import '../../../app/keep_awake_controller.dart';
import '../../../app/settings_controller.dart';
import '../../../app/shell.dart';
import '../../../core/db/database.dart';
import '../../../core/db/tables.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../songs/data/song_repository.dart';
import '../../songs/presentation/chordpro/song_display_settings.dart';
import '../../songs/presentation/song_reader.dart';
import '../../songs/presentation/song_toolbar.dart';
import '../data/service_notes_watch.dart';
import '../data/service_repository.dart';
import 'service_element_meta.dart';
import 'widgets/horizontal_swipe_navigator.dart';
import 'widgets/service_notes_panel.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Non-musician focused service view modeled on Planning Leader Mode.
class MinimalLeaderViewPage extends ConsumerStatefulWidget {
  const MinimalLeaderViewPage({super.key, required this.serviceId});

  final String serviceId;

  @override
  ConsumerState<MinimalLeaderViewPage> createState() =>
      _MinimalLeaderViewPageState();
}

class _MinimalLeaderViewPageState extends ConsumerState<MinimalLeaderViewPage> {
  int _tabIndex = 0;
  String? _currentElementId;
  bool _showOrderList = false;
  bool _sideRailCollapsed = false;
  bool _hidChords = false;
  String? _chordDefaultAppliedFor;
  SongDisplaySettingsController? _displaySettings;

  static const _sideRailExpandedWidth = 240.0;
  static const _sideRailCollapsedWidth = 56.0;

  List<ServiceElement> _sorted(ServiceRow service) {
    return List<ServiceElement>.from(service.elements)
      ..sort((a, b) => (a.position ?? 0).compareTo(b.position ?? 0));
  }

  void _ensureCurrent(List<ServiceElement> elements) {
    if (elements.isEmpty) {
      _currentElementId = null;
      return;
    }
    final valid =
        _currentElementId != null &&
        elements.any((e) => e.id == _currentElementId);
    if (!valid) _currentElementId = elements.first.id;
  }

  void _applyChordDefault(ServiceElement element) {
    if (element.type != 'song' || element.songId == null) return;
    if (_chordDefaultAppliedFor == element.id) return;
    _chordDefaultAppliedFor = element.id;
    _displaySettings ??= ref.read(songDisplaySettingsProvider.notifier);
    if (!ref.read(songDisplaySettingsProvider).showChords) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hidChords) return;
      _displaySettings?.setShowChords(false, persist: false);
      _hidChords = true;
    });
  }

  void _restoreChords() {
    if (!_hidChords || _displaySettings == null) return;
    _displaySettings!.setShowChords(
      _displaySettings!.persistedShowChords,
      persist: false,
    );
    _hidChords = false;
  }

  void _selectElement(ServiceElement element) {
    final changed = element.id != _currentElementId;
    if (changed) {
      _restoreChords();
      _chordDefaultAppliedFor = null;
    }
    setState(() {
      _currentElementId = element.id;
      _tabIndex = 0;
      _showOrderList = false;
    });
    if (changed) _applyChordDefault(element);
  }

  void _goToIndex(int index, List<ServiceElement> elements) {
    if (index < 0 || index >= elements.length) return;
    _selectElement(elements[index]);
  }

  void _onDestinationSelected(int index, List<ServiceElement> elements) {
    if (index == 1) {
      setState(() {
        _tabIndex = 1;
        _showOrderList = false;
      });
      ref.read(serviceNotesWatchProvider(widget.serviceId).notifier).markAllRead();
      return;
    }
    final canShowOrder = ref.read(settingsControllerProvider).serviceOrderSidePanel;
    final isTablet = MediaQuery.sizeOf(context).width >= kTabletBreakpoint;
    setState(() {
      if (_tabIndex == 0 && canShowOrder && !isTablet) {
        _showOrderList = !_showOrderList;
      } else {
        _tabIndex = 0;
        _showOrderList = false;
      }
    });
  }

  Map<String, String> _elementLabels(
    List<ServiceElement> elements,
    AppLocalizations l10n,
    ColorScheme colors,
  ) {
    return {
      for (final e in elements)
        e.id: e.title.trim().isNotEmpty
            ? e.title.trim()
            : serviceElementMeta(l10n, colors, e.type).label,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final serviceAsync = ref.watch(serviceByIdProvider(widget.serviceId));
    final settings = ref.watch(settingsControllerProvider);

    return KeepAwakeScope(
      child: serviceAsync.when(
        loading: () => Scaffold(
          appBar: AppBar(
            title: Text(l10n.servicesTitle),
            leading: BackButton(onPressed: () => context.pop()),
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (_, _) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.servicesTitle),
            leading: BackButton(onPressed: () => context.pop()),
          ),
          body: ErrorState(
            illustrationAsset: HosannaIllustrations.stateError,
            title: l10n.commonError,
            description: l10n.commonErrorDesc,
          ),
        ),
        data: (service) {
          if (service == null) {
            return Scaffold(
              appBar: AppBar(
                title: Text(l10n.servicesTitle),
                leading: BackButton(onPressed: () => context.pop()),
              ),
              body: EmptyState(
                illustrationAsset: HosannaIllustrations.emptyServices,
                title: l10n.servicesNotFound,
                description: l10n.servicesNotFoundDesc,
              ),
            );
          }

          final elements = _sorted(service);
          _ensureCurrent(elements);
          final currentIndex = elements.indexWhere(
            (e) => e.id == _currentElementId,
          );
          final current = currentIndex >= 0 ? elements[currentIndex] : null;
          if (current != null) _applyChordDefault(current);

          final labels = _elementLabels(
            elements,
            l10n,
            Theme.of(context).colorScheme,
          );
          final isTablet =
              MediaQuery.sizeOf(context).width >= kTabletBreakpoint;
          final useSideRail = settings.serviceOrderSidePanel && isTablet;
          final canShowOrder = settings.serviceOrderSidePanel;

          final content = _buildContent(
            l10n,
            service: service,
            elements: elements,
            current: current,
            currentIndex: currentIndex,
            labels: labels,
            canShowOrder: canShowOrder,
            useSideRail: useSideRail,
          );

          final body = useSideRail
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      width: _sideRailCollapsed
                          ? _sideRailCollapsedWidth
                          : _sideRailExpandedWidth,
                      child: _MinimalOrderRail(
                        elements: elements,
                        currentElementId: _currentElementId,
                        collapsed: _sideRailCollapsed,
                        onToggleCollapsed: () => setState(
                          () => _sideRailCollapsed = !_sideRailCollapsed,
                        ),
                        onSelect: _selectElement,
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: content),
                  ],
                )
              : content;

          return ServiceNotesIncomingListener(
            serviceId: widget.serviceId,
            suppressToast: _tabIndex == 1,
            onOpenNotes: () => setState(() {
              _tabIndex = 1;
              _showOrderList = false;
            }),
            child: Scaffold(
              body: body,
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tabIndex,
                onDestinationSelected: (i) =>
                    _onDestinationSelected(i, elements),
                destinations: [
                  NavigationDestination(
                    icon: const Icon(LucideIcons.list),
                    selectedIcon: const Icon(LucideIcons.list),
                    label: l10n.servicesTabElements,
                  ),
                  NavigationDestination(
                    icon: NotesUnreadBadge(
                      serviceId: widget.serviceId,
                      child: const Icon(LucideIcons.stickyNote),
                    ),
                    selectedIcon: NotesUnreadBadge(
                      serviceId: widget.serviceId,
                      child: const Icon(LucideIcons.stickyNote),
                    ),
                    label: l10n.servicesNotes,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(
    AppLocalizations l10n, {
    required ServiceRow service,
    required List<ServiceElement> elements,
    required ServiceElement? current,
    required int currentIndex,
    required Map<String, String> labels,
    required bool canShowOrder,
    required bool useSideRail,
  }) {
    if (_tabIndex == 1) {
      final elementTitle = current == null
          ? null
          : (labels[current.id]?.trim().isNotEmpty == true
                ? labels[current.id]!.trim()
                : l10n.servicesItemNotes);
      return ServiceNotesPanel(
        key: ValueKey('minimal-notes-${current?.id ?? 'service'}'),
        serviceId: widget.serviceId,
        elementId: current?.id,
        elementType: current?.type,
        elementLabels: labels,
        includeServiceWideSection: current != null,
        embedded: true,
        title: elementTitle ?? l10n.servicesTeamNotes,
        markReadWhenBuilt: true,
      );
    }

    if (elements.isEmpty) {
      return Column(
        children: [
          _MinimalTopBar(
            serviceName: service.name,
            title: l10n.servicesOrderTitle,
            positionLabel: l10n.servicesNoItems,
            onLeave: () => context.pop(),
          ),
          Expanded(
            child: EmptyState(
              illustrationAsset: HosannaIllustrations.emptyServiceItems,
              title: l10n.servicesNoItems,
              description: l10n.servicesNoItemsDesc,
            ),
          ),
        ],
      );
    }

    if (_showOrderList && canShowOrder && !useSideRail) {
      return Column(
        children: [
          _MinimalTopBar(
            serviceName: service.name,
            title: l10n.servicesOrderTitle,
            positionLabel: l10n.servicesItemOf(currentIndex + 1, elements.length),
            onLeave: () => context.pop(),
            onBackToViewer: () => setState(() => _showOrderList = false),
          ),
          Expanded(
            child: _MinimalOrderList(
              elements: elements,
              currentElementId: _currentElementId,
              onSelect: _selectElement,
            ),
          ),
        ],
      );
    }

    if (current == null) return const SizedBox.shrink();

    final isSong = current.type == 'song' && current.songId != null;
    final canPrev = currentIndex > 0;
    final canNext = currentIndex >= 0 && currentIndex < elements.length - 1;
    final positionLabel = '${currentIndex + 1} / ${elements.length}';
    final colors = Theme.of(context).colorScheme;
    final title = labels[current.id] ?? current.title;
    final meta = serviceElementMeta(l10n, colors, current.type);

    final body = isSong
        ? _MinimalSongBody(
            serviceId: widget.serviceId,
            songId: current.songId!,
            variantId: current.variantId,
            notes: current.notes,
            canPrev: canPrev,
            canNext: canNext,
            positionLabel: positionLabel,
            onPrev: () => _goToIndex(currentIndex - 1, elements),
            onNext: () => _goToIndex(currentIndex + 1, elements),
          )
        : HorizontalSwipeNavigator(
            canPrev: canPrev,
            canNext: canNext,
            showFloatingNav: false,
            positionLabel: positionLabel,
            onPrev: canPrev
                ? () => _goToIndex(currentIndex - 1, elements)
                : null,
            onNext: canNext
                ? () => _goToIndex(currentIndex + 1, elements)
                : null,
            child: _MinimalNonSongBody(element: current, meta: meta),
          );

    return Column(
      children: [
        _MinimalTopBar(
          serviceName: service.name,
          title: title,
          positionLabel: positionLabel,
          onLeave: () => context.pop(),
          showOrderButton: canShowOrder && !useSideRail,
          onOpenOrder: () => setState(() {
            _tabIndex = 0;
            _showOrderList = true;
          }),
          isSong: isSong,
        ),
        Expanded(child: body),
        _MinimalFooter(
          canPrev: canPrev,
          canNext: canNext,
          positionLabel: positionLabel,
          progress: elements.isEmpty
              ? 0
              : (currentIndex + 1) / elements.length,
          onPrev: canPrev ? () => _goToIndex(currentIndex - 1, elements) : null,
          onNext: canNext
              ? () => _goToIndex(currentIndex + 1, elements)
              : null,
        ),
      ],
    );
  }
}

class _MinimalTopBar extends StatelessWidget {
  const _MinimalTopBar({
    required this.serviceName,
    required this.title,
    required this.positionLabel,
    required this.onLeave,
    this.showOrderButton = false,
    this.onOpenOrder,
    this.onBackToViewer,
    this.isSong = false,
  });

  final String serviceName;
  final String title;
  final String positionLabel;
  final VoidCallback onLeave;
  final bool showOrderButton;
  final VoidCallback? onOpenOrder;
  final VoidCallback? onBackToViewer;
  final bool isSong;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(LucideIcons.arrowLeft),
              tooltip: l10n.servicesLeave,
              onPressed: onLeave,
            ),
            if (onBackToViewer != null)
              IconButton(
                icon: const Icon(LucideIcons.chevronLeft),
                tooltip: l10n.commonBack,
                onPressed: onBackToViewer,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    positionLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (showOrderButton)
              IconButton(
                icon: const Icon(LucideIcons.list),
                tooltip: l10n.servicesOrderTitle,
                onPressed: onOpenOrder,
              ),
            if (isSong) const SongToolbarButton(variantAsChips: true),
          ],
        ),
      ),
    );
  }
}

class _MinimalFooter extends StatelessWidget {
  const _MinimalFooter({
    required this.canPrev,
    required this.canNext,
    required this.positionLabel,
    required this.progress,
    required this.onPrev,
    required this.onNext,
  });

  final bool canPrev;
  final bool canNext;
  final String positionLabel;
  final double progress;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(LucideIcons.arrowLeft),
              tooltip: l10n.commonBack,
              onPressed: canPrev ? onPrev : null,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    positionLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(value: progress, minHeight: 4),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(LucideIcons.arrowRight),
              tooltip: l10n.commonNext,
              onPressed: canNext ? onNext : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _MinimalOrderRail extends StatelessWidget {
  const _MinimalOrderRail({
    required this.elements,
    required this.currentElementId,
    required this.collapsed,
    required this.onToggleCollapsed,
    required this.onSelect,
  });

  final List<ServiceElement> elements;
  final String? currentElementId;
  final bool collapsed;
  final VoidCallback onToggleCollapsed;
  final ValueChanged<ServiceElement> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      elevation: 1,
      shadowColor: Colors.transparent,
      child: SafeArea(
        right: false,
        child: collapsed
            ? Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: IconButton(
                      icon: const Icon(LucideIcons.chevronRight),
                      tooltip: l10n.servicesExpandOrderPanel,
                      onPressed: onToggleCollapsed,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 4, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.servicesOrderTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.chevronLeft),
                          tooltip: l10n.servicesCollapseOrderPanel,
                          onPressed: onToggleCollapsed,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _MinimalOrderList(
                      elements: elements,
                      currentElementId: currentElementId,
                      onSelect: onSelect,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _MinimalOrderList extends StatelessWidget {
  const _MinimalOrderList({
    required this.elements,
    required this.currentElementId,
    required this.onSelect,
  });

  final List<ServiceElement> elements;
  final String? currentElementId;
  final ValueChanged<ServiceElement> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
      itemCount: elements.length,
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final element = elements[index];
        final selected = element.id == currentElementId;
        final meta = serviceElementMeta(l10n, colors, element.type);
        final title = element.title.trim().isNotEmpty
            ? element.title.trim()
            : meta.label;
        return Material(
          key: ValueKey('minimal-order-element-${element.id}'),
          color: selected
              ? colors.primary.withValues(alpha: 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => onSelect(element),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${index + 1}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(meta.icon, size: 18, color: meta.color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: selected ? colors.primary : colors.onSurface,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MinimalNonSongBody extends StatelessWidget {
  const _MinimalNonSongBody({required this.element, required this.meta});

  final ServiceElement element;
  final ServiceElementMeta meta;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasPassage = element.passage != null && element.passage!.isNotEmpty;
    final hasContent = element.content != null && element.content!.isNotEmpty;
    final hasNotes = element.notes != null && element.notes!.isNotEmpty;
    final hasBody = hasPassage || hasContent || hasNotes;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: meta.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(meta.icon, color: meta.color, size: 30),
              ),
              const SizedBox(height: 14),
              Text(
                element.title.trim().isNotEmpty ? element.title : meta.label,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                meta.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (hasPassage) ...[
          const SizedBox(height: 12),
          _MinimalCard(
            label: l10n.servicesPassage,
            child: Text(
              element.passage!,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        if (hasContent) ...[
          const SizedBox(height: 12),
          _MinimalCard(
            label: l10n.servicesItems,
            child: Text(element.content!, style: theme.textTheme.bodyMedium),
          ),
        ],
        if (hasNotes) ...[
          const SizedBox(height: 12),
          _MinimalCard(
            label: l10n.servicesItemNotes,
            child: Text(
              element.notes!,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
        if (!hasBody) ...[
          const SizedBox(height: 24),
          EmptyState(
            illustrationAsset: HosannaIllustrations.emptyNotes,
            title: l10n.servicesElementEmpty,
            description: l10n.servicesElementEmptyDesc,
          ),
        ],
      ],
    );
  }
}

class _MinimalCard extends StatelessWidget {
  const _MinimalCard({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _MinimalSongBody extends ConsumerWidget {
  const _MinimalSongBody({
    required this.serviceId,
    required this.songId,
    required this.variantId,
    required this.notes,
    required this.canPrev,
    required this.canNext,
    required this.positionLabel,
    required this.onPrev,
    required this.onNext,
  });

  final String serviceId;
  final String songId;
  final String? variantId;
  final String? notes;
  final bool canPrev;
  final bool canNext;
  final String positionLabel;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final songAsync = ref.watch(songByIdProvider(songId));
    return songAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => ErrorState(
        illustrationAsset: HosannaIllustrations.stateError,
        title: l10n.commonError,
        description: l10n.commonErrorDesc,
      ),
      data: (song) => song == null
          ? EmptyState(
              illustrationAsset: HosannaIllustrations.emptySongs,
              title: l10n.songsNotFound,
              description: l10n.songsNotFoundDesc,
            )
          : SongReader(
              key: ValueKey(songId),
              content: song.content,
              notes: notes,
              serviceId: serviceId,
              showYoutube: false,
              songId: songId,
              plannedVariantId: variantId,
              canPrev: canPrev,
              canNext: canNext,
              positionLabel: positionLabel,
              onPrev: onPrev,
              onNext: onNext,
            ),
    );
  }
}
