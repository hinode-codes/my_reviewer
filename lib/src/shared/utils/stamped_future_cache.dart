import 'dart:async';

/// A bounded cache of in-flight or finished loads, keyed by [String].
///
/// Each entry carries a stamp. A lookup with a different stamp reloads, so a
/// caller invalidates by passing the value that changes when the data does.
class StampedFutureCache<V> {
  StampedFutureCache({required this.maxEntries});

  final int maxEntries;

  // Insertion order doubles as recency order: a hit is re-inserted at the
  // end, so the first key is always the least recently used.
  final Map<String, ({Object? stamp, Future<V> future})> _entries = {};

  /// Storing the Future (not the value) dedupes concurrent requests.
  Future<V> get(
    String key, {
    required Object? stamp,
    required Future<V> Function() load,
  }) {
    final hit = _entries.remove(key);

    if (hit != null && hit.stamp == stamp) {
      _entries[key] = hit;

      return hit.future;
    }

    final future = load();

    _entries[key] = (stamp: stamp, future: future);

    if (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }

    // Don't cache failures. The identity check keeps a late failure from
    // evicting a newer entry for the same key.
    unawaited(
      future.then<void>(
        (_) {},
        onError: (Object _) {
          if (identical(_entries[key]?.future, future)) {
            _entries.remove(key);
          }
        },
      ),
    );

    return future;
  }

  void remove(String key) => _entries.remove(key);

  void clear() => _entries.clear();
}
