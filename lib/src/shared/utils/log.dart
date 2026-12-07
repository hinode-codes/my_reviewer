import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';

/// Single switch for every timing log. kDebugMode is false in profile builds
/// too; use `!kReleaseMode` here to keep the logs when profiling.
const bool _timingEnabled = kDebugMode;

/// One clock per isolate. The logger's own timestamps only have 1 s
/// resolution, so this is what lets you order events to the millisecond.
final Stopwatch _clock = Stopwatch()..start();

/// Logs a point in time, e.g. a tap or a stage change.
void debugMark(String label) {
  if (!_timingEnabled) {
    return;
  }

  logger.info('[timing t=${_clock.elapsedMilliseconds}ms] $label');
}

/// Runs [action] and logs how long it took, even if it throws. With
/// [logOnlyIfOver] set, faster runs stay silent, which is for hot paths.
Future<T> debugTimed<T>(
  String label,
  Future<T> Function() action, {
  Duration? logOnlyIfOver,
}) async {
  if (!_timingEnabled) {
    return action();
  }

  final watch = Stopwatch()..start();

  try {
    return await action();
  } finally {
    final elapsed = watch.elapsed;

    if (logOnlyIfOver == null || elapsed >= logOnlyIfOver) {
      debugMark('$label took ${elapsed.inMilliseconds}ms');
    }
  }
}

// Frame budget at 60 Hz.
const Duration _frameBudget = Duration(milliseconds: 16);

/// Logs every frame whose build or raster time exceeded the frame budget.
/// Call once from main() after the binding is initialised.
void debugWatchFrames() {
  if (!_timingEnabled) {
    return;
  }

  SchedulerBinding.instance.addTimingsCallback((List<FrameTiming> timings) {
    for (final timing in timings) {
      if (timing.buildDuration > _frameBudget ||
          timing.rasterDuration > _frameBudget) {
        debugMark(
          'slow frame: build ${timing.buildDuration.inMilliseconds}ms, '
          'raster ${timing.rasterDuration.inMilliseconds}ms, '
          'total ${timing.totalSpan.inMilliseconds}ms',
        );
      }
    }
  });
}
