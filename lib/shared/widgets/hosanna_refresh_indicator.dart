import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// Pull-to-refresh with a goo drop that stretches out of a handle, snaps off
/// past the threshold and becomes a spinner. Port of the DesignBookmark HTML.
class HosannaRefreshIndicator extends StatefulWidget {
  const HosannaRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.backgroundColor,
    this.dropColor,
    this.onDropColor,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// Must be opaque: the list slides over the drop. Defaults to scaffold bg.
  final Color? backgroundColor;
  final Color? dropColor;
  final Color? onDropColor;

  @override
  State<HosannaRefreshIndicator> createState() =>
      _HosannaRefreshIndicatorState();
}

// ---- tiny spring engine (same maths as the HTML) ----
class _Spring {
  _Spring(this.x, this.k, this.c) : t = x;
  double x, v = 0, t, k, c;

  void step(double dt) {
    final a = -k * (x - t) - c * v;
    v += a * dt;
    x += v * dt;
  }

  void tune(double k, double c) {
    this.k = k;
    this.c = c;
  }

  bool get settled => (x - t).abs() < 0.01 && v.abs() < 0.01;
}

enum _Mode { idle, pulling, loading, settling }

class _HosannaRefreshIndicatorState extends State<HosannaRefreshIndicator>
    with SingleTickerProviderStateMixin {
  // tokens (match the HTML)
  static const double _threshold = 88;
  static const double _hold = 64;
  static const double _restY = 5;
  static const double _restScale = .25;
  static const double _gooHeight = 120;

  late final Ticker _ticker;
  Duration? _last;
  double _time = 0;

  final _p = _Spring(0, 260, 18); // list offset
  final _d = _Spring(_restY, 380, 20); // drop center y
  final _ds = _Spring(_restScale, 420, 18); // drop scale
  final _sp = _Spring(0, 400, 26); // spinner opacity / scale

  _Mode _mode = _Mode.idle;
  bool _armed = false;
  bool _atTop = true;
  bool _pulling = false;
  double _raw = 0;
  int? _pointer;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _wake() {
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
  }

  // Half speed at first so the threshold is easy to reach, then resistance.
  double _rubber(double d) {
    d = math.max(0, d);
    return d <= 180 ? d * .55 : 99 + 60 * (1 - 1 / ((d - 180) * .55 / 60 + 1));
  }

  // ---- simulation ----
  void _onTick(Duration elapsed) {
    final dtFrame = _last == null
        ? 1 / 60
        : ((elapsed - _last!).inMicroseconds / 1e6).clamp(0.0, 1 / 30);
    _last = elapsed;
    _time = elapsed.inMicroseconds / 1e6;

    const sub = 4;
    for (var i = 0; i < sub; i++) {
      final dt = dtFrame / sub;
      final p = (_p.x / _threshold).clamp(0.0, 1.0);
      switch (_mode) {
        case _Mode.pulling:
          _d.t = math.max(_restY, _p.x * .5);
          _ds.t = _restScale + (1 - _restScale) * p;
          _sp.t = 0;
        case _Mode.loading:
          _d.t = _hold / 2;
          _ds.t = 1;
          _sp.t = 1;
        case _Mode.idle:
        case _Mode.settling:
          _d.t = _restY;
          _ds.t = _restScale;
          _sp.t = 0;
      }
      _p.step(dt);
      _d.step(dt);
      _ds.step(dt);
      _sp.step(dt);
    }

    if (mounted) setState(() {});

    if (_mode == _Mode.idle &&
        _p.settled &&
        _d.settled &&
        _ds.settled &&
        _sp.settled) {
      _ticker.stop();
      _last = null;
    }
  }

  // ---- gesture handling ----
  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    _atTop = n.metrics.pixels <= n.metrics.minScrollExtent + 0.5;
    return false;
  }

  void _down(PointerDownEvent e) {
    if (_mode != _Mode.idle || _pointer != null) return;
    _pointer = e.pointer;
    _raw = 0;
    _pulling = false;
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer || _mode == _Mode.loading) return;

    final dy = e.delta.dy;
    if (!_pulling) {
      // start only when at top, moving down, and mostly vertical
      if (_atTop && dy > 0 && dy.abs() > e.delta.dx.abs()) {
        _pulling = true;
        _raw = 0;
        _mode = _Mode.pulling;
        _p.tune(900, 50);
        _armed = false;
        _wake();
      } else {
        return;
      }
    }

    _raw += dy;
    if (_raw <= 0) {
      // finger went back above the start: hand control back to the list
      _raw = 0;
      _pulling = false;
      _mode = _Mode.idle;
      _p.tune(260, 18);
      _p.t = 0;
      _armed = false;
      return;
    }

    _p.t = _rubber(_raw);
    final over = _p.t >= _threshold;
    if (over && !_armed) {
      _armed = true;
      _ds.v += 4;
      HapticFeedback.selectionClick();
    } else if (!over && _armed) {
      _armed = false;
    }
  }

  void _end(PointerEvent e) {
    if (e.pointer != _pointer) return;
    _pointer = null;
    if (!_pulling) return;
    _pulling = false;
    if (_p.t >= _threshold) {
      _refresh();
    } else {
      _mode = _Mode.idle;
      _p.tune(260, 18);
      _p.t = 0;
      _wake();
    }
  }

  Future<void> _refresh() async {
    _mode = _Mode.loading;
    _p.tune(260, 18);
    _p.t = _hold;
    _wake();

    try {
      // keep the spinner visible at least a moment so it never flashes
      await Future.wait([
        widget.onRefresh(),
        Future<void>.delayed(const Duration(milliseconds: 500)),
      ]);
    } catch (_) {
      // errors are the caller's job; we just stop spinning
    }
    if (!mounted) return;

    _mode = _Mode.settling;
    _p.tune(260, 18);
    _p.t = 0;
    _wake();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted && _mode == _Mode.settling) _mode = _Mode.idle;
    _wake(); // let the ticker notice everything settled and stop
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = widget.backgroundColor ?? theme.scaffoldBackgroundColor;
    final drop = widget.dropColor ?? theme.colorScheme.inverseSurface;
    final onDrop = widget.onDropColor ?? theme.colorScheme.onInverseSurface;

    return ClipRect(
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _end,
        onPointerCancel: _end,
        child: Stack(
          children: [
            // goo + spinner live behind the list and are revealed as it slides
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _gooHeight,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _GooPainter(
                    dropY: _d.x,
                    dropVelocity: _d.v,
                    dropScale: _ds.x,
                    spinner: _sp.x,
                    time: _time,
                    dropColor: drop,
                    onDropColor: onDrop,
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(0, _p.x),
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: ScrollConfiguration(
                  // no native bounce / glow: we own the overscroll
                  behavior: ScrollConfiguration.of(context).copyWith(
                    physics: const ClampingScrollPhysics(),
                    overscroll: false,
                  ),
                  child: SizedBox.expand(
                    child: ColoredBox(color: bg, child: widget.child),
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

class _GooPainter extends CustomPainter {
  _GooPainter({
    required this.dropY,
    required this.dropVelocity,
    required this.dropScale,
    required this.spinner,
    required this.time,
    required this.dropColor,
    required this.onDropColor,
  });

  final double dropY, dropVelocity, dropScale, spinner, time;
  final Color dropColor, onDropColor;

  // SVG goo matrix "0 0 0 22 -10" -> Flutter alpha offset is in 0..255
  static const _gooMatrix = <double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 22, -10 * 255,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final bounds = Rect.fromLTWH(-30, -30, size.width + 60, size.height + 60);
    final s = spinner.clamp(0.0, 1.0);

    // ---- goo layer: blur, then threshold alpha, so shapes fuse ----
    canvas.saveLayer(bounds, Paint()..colorFilter = const ColorFilter.matrix(_gooMatrix));
    canvas.saveLayer(
      bounds,
      Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
    );

    // handle
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 22, 2, 44, 6),
      const Radius.circular(3),
    );
    canvas.drawRRect(handle, Paint()..color = dropColor);

    // drop, stretched vertically while moving fast
    final st = 1 + (dropVelocity.abs() / 1600).clamp(0.0, .35);
    final dropPaint = Paint()..color = dropColor.withValues(alpha: 1 - s);
    canvas.save();
    canvas.translate(cx, dropY);
    canvas.scale(dropScale / st, dropScale * st);
    canvas.drawCircle(Offset.zero, 16, dropPaint);
    canvas.restore();

    canvas.restore(); // blur
    canvas.restore(); // threshold

    // ---- spinner: a clean circle on top of the goo ----
    if (s > 0.001) {
      final scale = .6 + .4 * s;
      final r = 16 * scale;
      final center = Offset(cx, dropY);
      canvas.drawCircle(center, r, Paint()..color = dropColor.withValues(alpha: s));

      final arcR = 6.67 * scale;
      final angle = time * 2 * math.pi / .8;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: arcR),
        -math.pi / 2 + angle,
        math.pi / 2,
        false,
        Paint()
          ..color = onDropColor.withValues(alpha: s)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * scale
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_GooPainter old) => true;
}