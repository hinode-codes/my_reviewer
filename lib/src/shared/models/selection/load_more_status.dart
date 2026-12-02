/// Where the "load the next page" side of a paged feed stands.
enum LoadMoreStatus {
  /// Nothing in flight and more items may exist.
  idle,

  /// The next page was requested and has not arrived yet.
  loading,

  /// The last request failed. Stays here until retryLoadMore, so scroll
  /// triggers cannot hammer a failing request.
  failed,

  /// The last emission returned fewer items than asked for.
  exhausted,
}
