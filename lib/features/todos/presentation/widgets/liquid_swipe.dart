// ignore_for_file: prefer_int_literals

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Swipe left to pull a liquid blob from the right edge. Releasing past the
/// threshold floods the row, collapses it and calls [onComplete].
class LiquidSwipe extends StatefulWidget {
  const LiquidSwipe({
    required this.onComplete,
    required this.color,
    required this.icon,
    required this.builder,
    super.key,
  });

  final VoidCallback onComplete;
  final Color color;
  final IconData icon;

  /// `complete` plays the same animation, for use by buttons.
  final Widget Function(BuildContext context, VoidCallback complete) builder;

  @override
  State<LiquidSwipe> createState() => _LiquidSwipeState();
}

class _LiquidSwipeState extends State<LiquidSwipe>
    with TickerProviderStateMixin {
  // How far the liquid has been pulled, in pixels.
  late final _pull = AnimationController.unbounded(vsync: this);
  late final _collapse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );

  double _width = 1;
  double _height = 1;
  double _fingerY = 0;
  double _drag = 0;
  bool _armed = false;
  bool _busy = false;

  TickerFuture _spring(double target, {double damping = 0.45}) {
    return _pull.animateWith(
      SpringSimulation(
        SpringDescription.withDampingRatio(
          mass: 1,
          stiffness: 350,
          ratio: damping,
        ),
        _pull.value,
        target,
        0,
        snapToEnd: true,
      ),
    );
  }

  void _start(DragStartDetails details) {
    if (_busy) return;
    _pull.stop();
    _drag = math.max(0, _pull.value);
    _fingerY = details.localPosition.dy;
  }

  void _update(DragUpdateDetails details) {
    if (_busy) return;
    _drag = (_drag - details.delta.dx).clamp(0.0, _width);
    _fingerY = details.localPosition.dy.clamp(0.0, _height);
    final armed = _drag > _width * 0.4;
    if (armed != _armed) unawaited(HapticFeedback.selectionClick());
    _armed = armed;
    _pull.value = _drag;
    setState(() {});
  }

  void _end() {
    if (_busy) return;
    _drag = 0;
    if (_armed) {
      unawaited(_complete());
    } else {
      unawaited(_spring(0));
    }
  }

  Future<void> _complete() async {
    if (_busy) return;
    _busy = true;
    _armed = true;
    // A button press has no finger position, so start from the middle.
    if (_pull.value <= 0) _fingerY = _height / 2;
    await _spring(_width, damping: 1);
    if (!mounted) return;
    await _collapse.reverse();
    if (!mounted) return;
    widget.onComplete();

    // If the item is still here (say the request failed), bring the row back.
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    _pull.value = 0;
    _armed = false;
    await _collapse.forward();
    _busy = false;
  }

  @override
  void dispose() {
    _pull.dispose();
    _collapse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor =
        ThemeData.estimateBrightnessForColor(widget.color) == Brightness.dark
        ? Colors.white
        : Colors.black87;

    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: _collapse, curve: Curves.easeInOut),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: _start,
        onHorizontalDragUpdate: _update,
        onHorizontalDragEnd: (_) => _end(),
        onHorizontalDragCancel: _end,
        child: ClipRect(
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _pull,
                builder: (context, child) => Transform.translate(
                  offset: Offset(-math.max(0, _pull.value) * 0.25, 0),
                  child: child,
                ),
                child: widget.builder(context, _complete),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      _width = box.maxWidth;
                      _height = box.maxHeight;
                      return AnimatedBuilder(
                        animation: _pull,
                        builder: (context, _) => _liquid(iconColor),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _liquid(Color iconColor) {
    final depth = math.max(0.0, _pull.value);
    final progress = math.min(1.0, depth / (_width * 0.4));

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _LiquidPainter(depth, _fingerY, widget.color),
          ),
        ),
        if (depth > 12)
          Positioned(
            right: math.max(8, depth - 52),
            top: (_fingerY - 22).clamp(0.0, math.max(0.0, _height - 44)),
            width: 44,
            height: 44,
            child: Transform.rotate(
              angle: (1 - progress) * math.pi / 2,
              child: Transform.scale(
                scale: _armed ? 1.3 : progress,
                child: Icon(widget.icon, color: iconColor),
              ),
            ),
          ),
      ],
    );
  }
}

class _LiquidPainter extends CustomPainter {
  const _LiquidPainter(this.depth, this.y, this.color);

  final double depth;
  final double y;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (depth <= 0) return;
    // Mirror so the path can be drawn from x = 0.
    canvas
      ..translate(size.width, 0)
      ..scale(-1, 1);
    final p = math.min(1.0, depth / size.width);
    final edge = depth * (0.2 + 0.8 * p * p);
    final lower = y + (size.height - y) * 0.5;

    final path = Path()
      ..lineTo(edge, 0)
      ..cubicTo(edge, y * 0.5, depth, y * 0.5, depth, y)
      ..cubicTo(depth, lower, edge, lower, edge, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LiquidPainter old) =>
      old.depth != depth || old.y != y || old.color != color;
}
