/// Structural rules every question must satisfy before it is saved.
/// `QuestionDraft.validate` and the import rules card both read these, so the
/// numbers shown to the user cannot drift from the numbers enforced.
abstract final class QuestionConstraints {
  /// Multiple-choice, true/false, and identification questions must have
  /// exactly this many options carrying the correct role.
  static const int correctOptionCount = 1;

  /// True/false questions have exactly this many options.
  static const int trueFalseOptionCount = 2;

  /// Multiple-choice questions need at least this many options.
  static const int minMultipleChoiceOptionCount = 2;

  /// Identification questions have exactly this many options (no distractors).
  static const int identificationOptionCount = 1;

  /// Fill-in-the-blank questions need at least this many ordered blanks
  /// (all carrying the correct role, no distractors; duplicate values allowed).
  static const int minFillInTheBlankOptionCount = 1;
}
