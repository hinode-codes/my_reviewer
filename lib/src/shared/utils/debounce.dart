import 'dart:async';

import 'package:flutter/foundation.dart';

class Debounce {
  Debounce({this.delay = const Duration(milliseconds: 250)});

  final Duration delay;

  Timer? _timer;

  bool get isPending => _timer?.isActive ?? false;

  /// Schedules [action] to run after [delay] of inactivity. Each new call
  /// cancels the previous one, so only the last action in a burst runs.
  /// Pass [force] = true to bypass debouncing and run immediately,
  /// cancelling anything pending.
  void call(VoidCallback action, {bool force = false}) {
    cancel();

    if (force) {
      action();

      return;
    }

    _timer = Timer(delay, () {
      _timer = null;

      action();
    });
  }

  void cancel() {
    _timer?.cancel();

    _timer = null;
  }

  void dispose() {
    cancel();
  }
}
