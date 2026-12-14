// models/move_blocked_exception.dart
/// A move was refused because a selected page is being transcribed. Thrown
/// before anything changed, so the database and disk are untouched.
class MoveBlockedException implements Exception {
  const MoveBlockedException();

  @override
  String toString() => 'MoveBlockedException: a page is being transcribed';
}
