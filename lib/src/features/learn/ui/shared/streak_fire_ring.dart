import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

class StreakFireRing extends StatefulWidget {
  const StreakFireRing({
    super.key,
    required this.progress,
    required this.hasActiveStreak,
    required this.child,
    this.size = 72,
    this.strokeWidth = 8,
    this.innerPadding,
  });

  /// Completion ratio from 0.0 to 1.0 (e.g., today's answered / daily goal).
  final double progress;

  /// Enables the animated fire sweep border and ember glow.
  final bool hasActiveStreak;

  /// Center content (e.g., [StreakFlameIcon] and streak count).
  final Widget child;

  final double size;
  final double strokeWidth;
  final double? innerPadding;

  @override
  State<StreakFireRing> createState() => _StreakFireRingState();
}

class _StreakFireRingState extends State<StreakFireRing> {
  static final _SharedFireClock _clock = _SharedFireClock.instance;

  Widget _buildRing(BuildContext context, Widget? child) {
    final trackColor = Theme.of(context).colorScheme.surfaceContainerHighest;

    return CustomPaint(
      painter: _StreakFireRingPainter(
        progress: widget.progress.clamp(0.0, 1.0),
        hasActiveStreak: widget.hasActiveStreak,
        phase: widget.hasActiveStreak ? _clock.phase : 0.0,
        strokeWidth: widget.strokeWidth,
        trackColor: trackColor,
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.all(widget.innerPadding ?? (widget.strokeWidth + 8)),
      child: Center(child: widget.child),
    );

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: widget.hasActiveStreak
          ? AnimatedBuilder(
              animation: _clock,
              builder: _buildRing,
              child: content,
            )
          : _buildRing(context, content),
    );
  }
}

class _SharedFireClock extends ChangeNotifier {
  _SharedFireClock._();

  static final _SharedFireClock instance = _SharedFireClock._();
  static const int _periodMicros = 2600 * 1000;

  Ticker? _ticker;
  int _listenerCount = 0;
  Duration _elapsed = Duration.zero;
  Duration _lastTickOffset = Duration.zero;

  double get phase => (_elapsed.inMicroseconds % _periodMicros) / _periodMicros;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _listenerCount++;
    _ensureTicking();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    _listenerCount = math.max(0, _listenerCount - 1);
    if (_listenerCount == 0) {
      _lastTickOffset = _elapsed;
      _ticker?.stop();
    }
  }

  void _ensureTicking() {
    _ticker ??= Ticker((elapsed) {
      _elapsed = _lastTickOffset + elapsed;
      notifyListeners();
    });
    if (!_ticker!.isActive) {
      _ticker!.start();
    }
  }
}

class _StreakFireRingPainter extends CustomPainter {
  const _StreakFireRingPainter({
    required this.progress,
    required this.hasActiveStreak,
    required this.phase,
    required this.strokeWidth,
    required this.trackColor,
  });

  final double progress;
  final bool hasActiveStreak;
  final double phase;
  final double strokeWidth;
  final Color trackColor;

  static const _emberDeep = Color(0xFFFF3D00);
  static const _emberMid = Color(0xFFFF9100);
  static const _emberHot = Color(0xFFFFEA00);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = -math.pi / 2;

    // Background track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (!hasActiveStreak && progress <= 0) return;

    final sweepAngle = hasActiveStreak
        ? (progress > 0 ? 2 * math.pi * progress : 2 * math.pi)
        : 2 * math.pi * progress;

    final fireShader = SweepGradient(
      startAngle: 0,
      endAngle: 2 * math.pi,
      colors: const [_emberDeep, _emberMid, _emberHot, _emberMid, _emberDeep],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      transform: GradientRotation(phase * 2 * math.pi),
    ).createShader(rect);

    // Outer blurred fire halo
    if (hasActiveStreak) {
      final glowPaint = Paint()
        ..shader = fireShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 1.35
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, strokeWidth * 0.75);

      canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);
    }

    // Crisp animated border stroke
    final arcPaint = Paint()
      ..shader = fireShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // Rising spark particles along the ring perimeter
    if (hasActiveStreak) {
      _paintSparks(canvas, center, radius);
    }
  }

  void _paintSparks(Canvas canvas, Offset center, double radius) {
    const sparkCount = 4;
    for (var i = 0; i < sparkCount; i++) {
      final localT = (phase + i / sparkCount) % 1.0;
      final angle = -math.pi / 2 + (i * math.pi * 0.5) + localT * 0.6;
      final radialDrift = radius + strokeWidth * 0.4 + localT * strokeWidth;
      final sparkPos = Offset(
        center.dx + math.cos(angle) * radialDrift,
        center.dy + math.sin(angle) * radialDrift - localT * 6,
      );
      final alpha = (1.0 - localT).clamp(0.0, 1.0);
      final sparkRadius = (1.0 - localT * 0.6) * 2.2;

      final sparkPaint = Paint()
        ..color = Color.lerp(
          _emberHot,
          _emberDeep,
          localT,
        )!.withValues(alpha: alpha);
      canvas.drawCircle(sparkPos, sparkRadius, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StreakFireRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.hasActiveStreak != hasActiveStreak ||
      oldDelegate.phase != phase ||
      oldDelegate.trackColor != trackColor;
}
