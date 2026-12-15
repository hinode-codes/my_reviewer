/// What a quiz is generated from. Exactly the source half of
/// QuizGenerationJobPayload; the sheet supplies the rest.
class QuizGenerationSource {
  const QuizGenerationSource({
    this.docIds = const [],
    this.sourceGroupId,
    this.sourceText,
    this.targetDeckId,
  });

  /// Specific pages (the selection in a group).
  final List<String> docIds;

  /// A whole group, used when [docIds] is empty.
  final String? sourceGroupId;

  /// Pasted notes.
  final String? sourceText;

  /// Append to this deck instead of creating one.
  final String? targetDeckId;

  bool get usesPages =>
      docIds.isNotEmpty ||
      (sourceGroupId != null && sourceGroupId!.trim().isNotEmpty);
}