/// Loads a closable resource on first use and shares one in-flight load
/// between concurrent callers. A failed load is not cached, so the next
/// [get] retries.
class LazyAsyncResource<T extends Object> {
  LazyAsyncResource({
    required this._load,
    required this._isOpen,
    required this._close,
  });

  final Future<T> Function() _load;
  final bool Function(T value) _isOpen;
  final Future<void> Function(T value) _close;

  T? _value;
  Future<T>? _loading;

  /// The last loaded value, or null if never loaded or disposed.
  /// It may be closed; check with the same rule as [isOpen].
  T? get current => _value;

  Future<T> get() {
    final existing = _value;

    if (existing != null && _isOpen(existing)) {
      return Future.value(existing);
    }

    return _loading ??= _start();
  }

  Future<T> _start() async {
    // Yield once so `_loading` is assigned before this body can finish.
    // Without it, a load that throws synchronously would clear `_loading`
    // first and then get stored, caching the failure forever.
    await null;

    try {
      final value = await _load();
      _value = value;

      return value;
    } finally {
      _loading = null;
    }
  }

  Future<void> dispose() async {
    final inFlight = _loading;

    if (inFlight != null) {
      try {
        await inFlight;
      } catch (_) {}
    }

    final value = _value;
    _value = null;

    if (value != null && _isOpen(value)) {
      await _close(value);
    }
  }
}
