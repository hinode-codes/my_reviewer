import 'dart:async';

import 'package:flutter/foundation.dart';

/// How often the countdown ticks. Each tick lowers [CountdownController.remaining]
/// by exactly this much; it is not measured against the clock, so it can drift
/// slightly if the app is suspended.
const _countdownTick = Duration(seconds: 1);

/// One countdown run: starts counting down from [duration] as soon as it is
/// created and notifies listeners on every tick, including the one that
/// reaches zero.
///
/// It never notifies on creation. To restart, dispose it and create a new one;
/// that keeps a restart safe to do from `didUpdateWidget`, where notifying
/// would trigger a rebuild while the tree is already building.
class CountdownController extends ChangeNotifier {
  CountdownController(Duration duration)
    : _remaining = duration > Duration.zero ? duration : Duration.zero {
    if (_remaining > Duration.zero) {
      _timer = Timer.periodic(_countdownTick, (_) => _tick());
    }
  }

  Timer? _timer;
  Duration _remaining;

  Duration get remaining => _remaining;

  void _tick() {
    _remaining -= _countdownTick;

    if (_remaining <= Duration.zero) {
      _remaining = Duration.zero;
      _timer?.cancel();
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
