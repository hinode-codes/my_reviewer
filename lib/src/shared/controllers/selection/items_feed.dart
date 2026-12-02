import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/models/selection/load_more_status.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';

/// Builds a live query that returns at most [limit] items.
typedef ItemsStreamFactory<T> = Stream<List<T>> Function(int limit);

/// A live, read-only, growing list fed by a limit-based stream.
///
/// Owns the subscription, its status and the window size. It knows nothing
/// about selection or deletion, so any screen that shows a stream of items
/// can compose it.
///
/// Unlike a single fixed stream, the subscription is replaced when the
/// window grows. Items are never cleared in between, so the grid does not
/// flash a spinner and the scroll position holds.
class ItemsFeed<T> extends ChangeNotifier {
  ItemsFeed(this._streamFor, {required this.pageSize, List<T>? initialItems})
    : _items = List.unmodifiable(initialItems ?? const []),
      // Seeded items let the first frame show the grid instead of a
      // spinner, which is what gives a Hero something to land on.
      _itemsStatus = initialItems == null
          ? ItemsStatus.loading
          : ItemsStatus.ready,
      // The first window covers the seeded items, so the first emission
      // does not shrink the grid the Hero just landed on.
      _limit = max(pageSize, initialItems?.length ?? 0) {
    _subscribe();
  }

  final ItemsStreamFactory<T> _streamFor;
  final int pageSize;

  StreamSubscription<List<T>>? _subscription;

  /// Tags each subscription so a late event from a replaced one is dropped.
  int _generation = 0;

  int _limit;

  List<T> _items;
  List<T> get items => _items;

  ItemsStatus _itemsStatus;
  ItemsStatus get itemsStatus => _itemsStatus;

  Object? _itemsError;
  Object? get itemsError => _itemsError;

  LoadMoreStatus _loadMoreStatus = LoadMoreStatus.idle;
  LoadMoreStatus get loadMoreStatus => _loadMoreStatus;

  void _subscribe() {
    unawaited(_subscription?.cancel());

    final generation = ++_generation;
    _subscription = _streamFor(_limit).listen(
      (items) => _onItems(items, generation),
      onError: (Object error) => _onItemsError(error, generation),
    );
  }

  /// Safe to call repeatedly (scroll ticks, itemBuilder): anything but
  /// [LoadMoreStatus.idle] is a no-op, which is the whole concurrency guard.
  ///
  /// Notifies synchronously, so call it from a scroll listener or a
  /// post-frame callback, never from inside build.
  void loadMore() {
    if (_itemsStatus != ItemsStatus.ready ||
        _loadMoreStatus != LoadMoreStatus.idle) {
      return;
    }

    _loadMoreStatus = LoadMoreStatus.loading;
    _limit += pageSize;
    _subscribe();

    notifyListeners();
  }

  /// The explicit retry tap after a failed page.
  void retryLoadMore() {
    if (_loadMoreStatus != LoadMoreStatus.failed) return;

    _loadMoreStatus = LoadMoreStatus.idle;
    loadMore();
  }

  void _onItems(List<T> items, int generation) {
    if (generation != _generation) return;

    _items = List.unmodifiable(items);
    _itemsStatus = ItemsStatus.ready;
    _itemsError = null;

    // A failed page stays failed until the retry tap. Everything else is
    // derived from the emission, so an insert after "exhausted" reopens
    // loading and a delete never marks a full window as exhausted (the
    // query backfills it while more rows exist).
    if (_loadMoreStatus != LoadMoreStatus.failed) {
      _loadMoreStatus = items.length < _limit
          ? LoadMoreStatus.exhausted
          : LoadMoreStatus.idle;
    }

    notifyListeners();
  }

  void _onItemsError(Object error, int generation) {
    if (generation != _generation) return;

    if (_loadMoreStatus == LoadMoreStatus.loading) {
      // A failed page must not discard the items already on screen. Fall
      // back to the previous window so live updates keep flowing.
      _limit -= pageSize;
      _loadMoreStatus = LoadMoreStatus.failed;
      _subscribe();
    } else {
      _itemsStatus = ItemsStatus.failed;
      _itemsError = error;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
