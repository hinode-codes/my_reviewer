import 'dart:async';

import 'package:flutter/material.dart';

/// Shows a live client-side elapsed time while [isRunning] is true.
/// Once the task finishes (success or failure), pass the authoritative
/// [finalElapsedMs] and the widget shows that instead of its own estimate.
///
/// Usage:
/// ```dart
/// LiveElapsedText(
///   isRunning: state.isProcessing,
///   finalElapsedMs: state.result?.elapsedMs, // null until done
/// )
/// ```
class LiveElapsedText extends StatefulWidget {
  const LiveElapsedText({
    super.key,
    required this.isRunning,
    this.finalElapsedMs,
    this.initialElapsedMs = 0,
    this.style,
  });

  final bool isRunning;
  final int? finalElapsedMs;

  /// Elapsed time already accrued when the live count begins. Pass this only
  /// when resuming a stale/in-flight job (e.g. its stored elapsedMs); leave
  /// at 0 for a fresh run. Read once at the start of each run.
  final int initialElapsedMs;
  final TextStyle? style;

  @override
  State<LiveElapsedText> createState() => _LiveElapsedTextState();
}

class _LiveElapsedTextState extends State<LiveElapsedText> {
  static const _tickInterval = Duration(milliseconds: 100);

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  int _baseMs = 0;

  @override
  void initState() {
    super.initState();
    if (widget.isRunning) {
      _baseMs = widget.initialElapsedMs;
      _startTicking();
    }
  }

  @override
  void didUpdateWidget(LiveElapsedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !oldWidget.isRunning) {
      _stopwatch.reset(); // new run
      _baseMs = widget.initialElapsedMs;
      _startTicking();
    } else if (!widget.isRunning && oldWidget.isRunning) {
      _stopTicking();
    }
  }

  void _startTicking() {
    _stopwatch.start();
    _timer?.cancel();
    _timer = Timer.periodic(_tickInterval, (_) => setState(() {}));
  }

  void _stopTicking() {
    _stopwatch.stop();
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String format(int ms) {
    final totalSeconds = ms / 1000;
    if (totalSeconds < 60) return '${totalSeconds.toStringAsFixed(1)}s';
    final minutes = ms ~/ 60000;
    final seconds = (ms % 60000) / 1000;
    return '${minutes}m ${seconds.toStringAsFixed(1)}s';
  }

  @override
  Widget build(BuildContext context) {
    final ms =
        widget.finalElapsedMs ?? (_baseMs + _stopwatch.elapsedMilliseconds);
    return Text(
      format(ms),
      style: (widget.style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
