import 'dart:math';

/// Suggests a throwaway deck name so the name screen never starts blank.
/// The words are deliberately plain; the user is expected to rename it.
abstract final class RandomDeckName {
  static const List<String> _adjectives = [
    'Brave',
    'Clever',
    'Curious',
    'Swift',
    'Bright',
    'Quiet',
    'Mighty',
    'Lucky',
    'Sunny',
    'Witty',
    'Bold',
    'Calm',
    'Eager',
    'Gentle',
    'Jolly',
  ];

  static const List<String> _nouns = [
    'Otter',
    'Falcon',
    'Panda',
    'Comet',
    'Maple',
    'Tiger',
    'Lantern',
    'Harbor',
    'Pebble',
    'Orchid',
    'Badger',
    'Meteor',
    'Willow',
    'Fox',
    'Koala',
  ];

  static String generate({Random? random}) {
    final rng = random ?? Random();
    final adjective = _adjectives[rng.nextInt(_adjectives.length)];
    final noun = _nouns[rng.nextInt(_nouns.length)];
    return '$adjective $noun';
  }
}
