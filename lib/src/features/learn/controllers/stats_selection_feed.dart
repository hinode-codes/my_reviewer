import 'dart:async';

import 'package:my_reviewer/src/shared/controllers/selection/selectable_items.dart';

/// Bridges an in-memory reactive list into [SelectableItems] so stats screens
/// reuse the app's standard selection state and pop handling.
final class StatsSelectionFeed<T> {
  StatsSelectionFeed({required String Function(T item) keyOf}) {
    selection = SelectableItems<T>(
      itemsFor: _watchSlice,
      pageSize: _unboundedPageSize,
      keyOf: keyOf,
      initialItems: const [],
    );
  }

  /// Stats compute all-time aggregates in memory, so selection holds the full
  /// computed list without paging.
  static const int _unboundedPageSize = 100000;

  final StreamController<List<T>> _controller =
      StreamController<List<T>>.broadcast();
  List<T> _latest = const [];
  bool _disposed = false;

  late final SelectableItems<T> selection;

  Stream<List<T>> _watchSlice(int limit) async* {
    yield _slice(_latest, limit);
    yield* _controller.stream.map((items) => _slice(items, limit));
  }

  List<T> _slice(List<T> items, int limit) {
    if (items.length <= limit) return items;
    return items.sublist(0, limit);
  }

  void update(List<T> items) {
    if (_disposed) return;
    _latest = List.unmodifiable(items);
    _controller.add(_latest);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    selection.dispose();
    unawaited(_controller.close());
  }
}
