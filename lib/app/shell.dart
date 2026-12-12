import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/permissions/permissions.dart';
import '../features/auth/domain/auth_controller.dart';
import '../features/songs/domain/library_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../shared/widgets/shell_insets.dart';
import 'design/tokens.dart';
import 'hosanna_drawer.dart';
import 'nav_branches.dart';
import 'providers.dart';
import 'settings_controller.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Breakpoint (logical pixels) at which the app switches to the tablet layout
/// (persistent sidebar instead of a drawer + floating bottom bar).
const double kTabletBreakpoint = 750;

/// Branches that hide the floating bottom nav bar.
///
/// The bar only ever links to Songs and Services. Folders and Collections
/// keep it visible so musicians can jump back to those hubs; tools
/// (metronome, circle of fifths, tuner), Settings, and Agenda hide it so it does not
/// cover content without a selected destination. Those branches are reached
/// through the drawer/sidebar instead.
const Set<int> kBranchesWithoutNavBar = {
  kMetronomeBranch,
  kCircleOfFifthsBranch,
  kSettingsBranch,
  kAgendaBranch,
  kTunerBranch,
};

/// Responsive shell: phones get a slide-in drawer + floating bottom bar;
/// tablets get a persistent, retractable sidebar (mirroring the React app's
/// tablet sidebar).
class HosannaShell extends ConsumerStatefulWidget {
  const HosannaShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<HosannaShell> createState() => _HosannaShellState();
}

class _HosannaShellState extends ConsumerState<HosannaShell> {
  void _goBranch(int index) {
    // Guard against a stale route table (e.g. hot reload keeping the old
    // GoRouter with fewer branches) — goBranch asserts on out-of-range
    // indices, so ignore them instead of crashing.
    final shell = widget.navigationShell;
    if (index < 0 || index >= shell.route.branches.length) return;
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  /// Songs destination: always land on the full library.
  void _goSongsHub() {
    ref.read(libraryControllerProvider.notifier).selectAll();
    _goBranch(kSongsBranch);
  }

  /// Navigates to the role's home branch, resetting the songs hub when needed.
  void _goHome(int homeBranch) {
    if (homeBranch == kSongsBranch) {
      _goSongsHub();
    } else {
      _goBranch(homeBranch);
    }
  }

  void _syncBranchIndex() {
    final index = widget.navigationShell.currentIndex;
    if (ref.read(shellBranchIndexProvider) == index) return;
    ref.read(shellBranchIndexProvider.notifier).state = index;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncBranchIndex();
    });
  }

  @override
  void didUpdateWidget(covariant HosannaShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncBranchIndex();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sidebarCollapsed = ref.watch(sidebarCollapsedProvider);
    final currentBranch = widget.navigationShell.currentIndex;
    final musicianMode = ref.watch(settingsControllerProvider).musicianMode;
    final homeBranch = homeBranchFor(musicianMode: musicianMode);
    // Services leads in non-musician mode; the tools (metronome, circle of
    // fifths) live in the sidebar/drawer only.
    final songsDestination = _NavItem(
      branch: kSongsBranch,
      icon: LucideIcons.music,
      selectedIcon: LucideIcons.music,
      label: l10n.navSongs,
    );
    final servicesDestination = _NavItem(
      branch: kServicesBranch,
      icon: LucideIcons.calendar,
      selectedIcon: LucideIcons.calendar,
      label: l10n.navServices,
    );
    final destinations = musicianMode
        ? [songsDestination, servicesDestination]
        : [servicesDestination, songsDestination];
    final selectedDestination = destinations.indexWhere(
      (d) => d.branch == currentBranch,
    );
    final navAllowed = ref.watch(shellNavVisibleProvider);
    final hasServiceAccess = ref.watch(
      canPermissionProvider(AppPermission.serviceAccess),
    );
    final showNavBar =
        hasServiceAccess &&
        navAllowed &&
        !kBranchesWithoutNavBar.contains(currentBranch);
    final auth = ref.watch(authControllerProvider);
    final showSubWarning = auth.isAuthenticated && !auth.hasActiveSubscription;

    Widget withOpticalInsets(Widget child) {
      final overlay = showNavBar ? shellBottomContentPadding(context) : 0.0;
      return ShellOpticalInsets(bottomNavOverlay: overlay, child: child);
    }

    Widget withSubscriptionBanner(Widget child) {
      if (!showSubWarning) return withOpticalInsets(child);
      final theme = Theme.of(context);
      return withOpticalInsets(
        Column(
          children: [
            Material(
              color: theme.colorScheme.errorContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.alertTriangle,
                        size: 18,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.settingsSubscriptionInactiveDesc,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return PopScope(
      canPop: currentBranch == homeBranch,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || currentBranch == homeBranch) return;
        _goHome(homeBranch);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= kTabletBreakpoint;

          if (isTablet) {
            return Scaffold(
              key: ref.watch(shellScaffoldKeyProvider),
              body: withSubscriptionBanner(
                Row(
                  children: [
                    _TabletSidebar(
                      collapsed: sidebarCollapsed,
                      currentBranch: widget.navigationShell.currentIndex,
                      onNavigate: _goBranch,
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(child: widget.navigationShell),
                          if (showNavBar)
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: _FloatingNavBar(
                                selectedIndex: selectedDestination,
                                onSelected: (index) {
                                  _goHome(destinations[index].branch);
                                },
                                destinations: destinations,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            key: ref.watch(shellScaffoldKeyProvider),
            body: withSubscriptionBanner(widget.navigationShell),
            drawer: HosannaDrawer(
              currentBranch: widget.navigationShell.currentIndex,
              onNavigate: _goBranch,
            ),
            extendBody: true,
            bottomNavigationBar: showNavBar
                ? _FloatingNavBar(
                    selectedIndex: selectedDestination,
                    onSelected: (index) {
                      _goHome(destinations[index].branch);
                    },
                    destinations: destinations,
                  )
                : null,
          );
        },
      ),
    );
  }
}

class _TabletSidebar extends StatelessWidget {
  const _TabletSidebar({
    required this.collapsed,
    required this.currentBranch,
    required this.onNavigate,
  });

  final bool collapsed;
  final int currentBranch;
  final void Function(int branchIndex) onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = collapsed ? 76.0 : 288.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      width: width,
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: HosannaNavContent(
          collapsed: collapsed,
          currentBranch: currentBranch,
          onNavigate: onNavigate,
        ),
      ),
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
  });

  static const Duration _indicatorDuration = Duration(milliseconds: 280);
  static const Curve _indicatorCurve = Curves.easeOutCubic;

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<_NavItem> destinations;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final tokens = HosannaTokens.of(context);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(56, 0, 56, 12),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: HosannaRadii.navPill,
          border: Border.all(color: tokens.cardBorder),
          boxShadow: HosannaElevation.floating(theme.brightness),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final count = destinations.length;
            final slotWidth = count == 0 ? 0.0 : constraints.maxWidth / count;
            final showIndicator = selectedIndex >= 0 && selectedIndex < count;

            return Stack(
              children: [
                if (showIndicator)
                  AnimatedPositioned(
                    duration: _indicatorDuration,
                    curve: _indicatorCurve,
                    left: selectedIndex * slotWidth + 4,
                    width: slotWidth - 8,
                    top: 6,
                    bottom: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.selectedNav,
                        borderRadius: BorderRadius.circular(HosannaRadii.pill),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      Expanded(
                        child: _NavButton(
                          key: ValueKey('shell-nav-${destinations[i].branch}'),
                          item: destinations[i],
                          selected: i == selectedIndex,
                          onTap: () => onSelected(i),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    // No Material ink splash — it sits still while the sliding indicator moves
    // and reads as a second highlight until it fades.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? item.selectedIcon : item.icon, color: color),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.branch,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  /// Shell branch this destination navigates to (see [nav_branches]).
  final int branch;

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
