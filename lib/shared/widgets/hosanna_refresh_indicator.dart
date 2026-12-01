import 'dart:math' as math;

import 'package:flutter/material.dart';

class HosannaRefreshIndicator extends StatefulWidget {
  const HosannaRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<HosannaRefreshIndicator> createState() =>
      _HosannaRefreshIndicatorState();
}

class _HosannaRefreshIndicatorState extends State<HosannaRefreshIndicator> {
  RefreshIndicatorStatus? _status;
  double _pullDistance = 0;

  void _onStatusChanged(RefreshIndicatorStatus? status) {
    if (!mounted) return;
    setState(() {
      _status = status;
      if (status == RefreshIndicatorStatus.refresh ||
          status == RefreshIndicatorStatus.snap) {
        _pullDistance = math.max(_pullDistance, 88);
      } else if (status == null ||
          status == RefreshIndicatorStatus.done ||
          status == RefreshIndicatorStatus.canceled) {
        _pullDistance = 0;
      }
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.extentBefore != 0) return false;

    final delta = switch (notification) {
      OverscrollNotification(:final overscroll) => overscroll.abs(),
      ScrollUpdateNotification(scrollDelta: final delta?) when delta < 0 =>
        -delta,
      _ => 0.0,
    };
    if (delta > 0 && _status != RefreshIndicatorStatus.refresh) {
      setState(() => _pullDistance = (_pullDistance + delta).clamp(0, 120));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible =
        _status != null &&
        _status != RefreshIndicatorStatus.done &&
        _status != RefreshIndicatorStatus.canceled;
    final refreshing = _status == RefreshIndicatorStatus.refresh;
    final progress = (_pullDistance / 88).clamp(0.0, 1.0);
    final position = math.min(_pullDistance * 0.48, 56.0);

    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          RefreshIndicator.noSpinner(
            onRefresh: widget.onRefresh,
            onStatusChange: _onStatusChanged,
            child: widget.child,
          ),
          if (visible)
            Positioned(
              top: 4 + position,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOutBack,
                    switchOutCurve: Curves.easeIn,
                    child: refreshing
                        ? Container(
                            key: const ValueKey('refreshing'),
                            width: 36,
                            height: 36,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.inverseSurface,
                              shape: BoxShape.circle,
                            ),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onInverseSurface,
                            ),
                          )
                        : Transform.scale(
                            key: const ValueKey('droplet'),
                            scaleY: 0.72 + 0.48 * progress,
                            child: CustomPaint(
                              size: const Size.square(32),
                              painter: _RefreshDropPainter(
                                theme.colorScheme.inverseSurface,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RefreshDropPainter extends CustomPainter {
  const _RefreshDropPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..cubicTo(
        size.width * 0.42,
        size.height * 0.2,
        size.width * 0.08,
        size.height * 0.55,
        size.width * 0.08,
        size.height * 0.72,
      )
      ..arcToPoint(
        Offset(size.width * 0.92, size.height * 0.72),
        radius: Radius.circular(size.width * 0.42),
      )
      ..cubicTo(
        size.width * 0.92,
        size.height * 0.55,
        size.width * 0.58,
        size.height * 0.2,
        size.width / 2,
        0,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RefreshDropPainter oldDelegate) =>
      oldDelegate.color != color;
}
