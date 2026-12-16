import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

class StreakFlameIcon extends StatelessWidget {
  const StreakFlameIcon({super.key, required this.isLit, this.size = 24});

  final bool isLit;
  final double size;

  static final _SharedFlameClock _clock = _SharedFlameClock.instance;

  @override
  Widget build(BuildContext context) {
    if (!isLit) {
      return Icon(Icons.local_fire_department_outlined, size: size);
    }

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _clock,
        builder: (context, _) {
          return CustomPaint(
            painter: _FlickeringFlamePainter(phase: _clock.phase),
          );
        },
      ),
    );
  }
}

class _SharedFlameClock extends ChangeNotifier {
  _SharedFlameClock._();

  static final _SharedFlameClock instance = _SharedFlameClock._();
  static const int _periodMicros = 1400 * 1000;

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

class _FlickeringFlamePainter extends CustomPainter {
  const _FlickeringFlamePainter({required this.phase});

  final double phase;

  static const _outerFire = Color(0xFFFF3D00);
  static const _midFire = Color(0xFFFF9100);
  static const _coreFire = Color(0xFFFFEA00);

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase * 2 * math.pi;
    final swayTop =
        math.sin(t) * size.width * 0.08 + math.cos(t * 2) * size.width * 0.03;
    final heightPulse = 1.0 + math.sin(t * 3) * 0.05;

    final w = size.width;
    final h = size.height;

    final glowPaint = Paint()
      ..color = _midFire.withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.22);
    canvas.drawCircle(Offset(w * 0.5, h * 0.6), w * 0.34, glowPaint);

    final outerPath = _buildFlamePath(
      w: w,
      h: h,
      scaleX: 1.0,
      scaleY: heightPulse,
      tipOffsetX: swayTop,
    );
    final outerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [_outerFire, _midFire],
      ).createShader(Offset.zero & size);
    canvas.drawPath(outerPath, outerPaint);

    final innerPath = _buildFlamePath(
      w: w,
      h: h,
      scaleX: 0.62,
      scaleY: 0.68 * heightPulse,
      tipOffsetX: swayTop * 0.65,
    );
    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [_midFire, _coreFire],
      ).createShader(Offset.zero & size);
    canvas.drawPath(innerPath, innerPaint);
  }

  Path _buildFlamePath({
    required double w,
    required double h,
    required double scaleX,
    required double scaleY,
    required double tipOffsetX,
  }) {
    final cx = w * 0.5;
    final bottomY = h * 0.92;
    final flameHeight = h * 0.84 * scaleY;
    final halfWidth = w * 0.36 * scaleX;
    final tipX = cx + tipOffsetX;
    final tipY = bottomY - flameHeight;

    return Path()
      ..moveTo(cx, bottomY)
      ..cubicTo(
        cx - halfWidth * 1.15,
        bottomY,
        cx - halfWidth * 1.05,
        bottomY - flameHeight * 0.48,
        tipX,
        tipY,
      )
      ..cubicTo(
        cx + halfWidth * 1.05,
        bottomY - flameHeight * 0.48,
        cx + halfWidth * 1.15,
        bottomY,
        cx,
        bottomY,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant _FlickeringFlamePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
