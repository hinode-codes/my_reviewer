/// Structural rules every question must satisfy before it is saved.
/// `QuestionDraft.validate` and the import rules card both read these, so the
/// numbers shown to the user cannot drift from the numbers enforced.
abstract final class QuestionConstraints {
  /// Exactly one option must carry the correct role.
  static const int correctOptionCount = 1;

  /// True/false questions have exactly this many options.
  static const int trueFalseOptionCount = 2;

  /// Multiple-choice questions need at least this many options.
  static const int minMultipleChoiceOptionCount = 2;
}
