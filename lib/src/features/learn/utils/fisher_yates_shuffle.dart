import 'dart:math';

/// Returns a new list containing all elements of [items] shuffled uniformly
/// using the Fisher-Yates algorithm.
List<T> fisherYatesShuffle<T>(Iterable<T> items, [Random? random]) {
  final list = List<T>.of(items);
  final rng = random ?? Random();

  for (var i = list.length - 1; i > 0; i--) {
    final j = rng.nextInt(i + 1);
    final temp = list[i];
    list[i] = list[j];
    list[j] = temp;
  }

  return list;
}
