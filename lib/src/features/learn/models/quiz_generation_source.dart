/// What a quiz is generated from. Exactly the source half of
/// QuizGenerationJobPayload; the sheet supplies the rest.
class QuizGenerationSource {
  const QuizGenerationSource({
    this.docIds = const [],
    this.tempImagePaths = const [],
    this.saveScannedDocuments = false,
    this.sourceGroupId,
    this.sourceText,
    this.targetDeckId,
  });

  /// Specific pages (the selection in a group).
  final List<String> docIds;

  /// Temporary scanned page paths from quick scan (not yet saved to the
  /// scanned documents library).
  final List<String> tempImagePaths;

  /// When `true` and [tempImagePaths] is non-empty, save these scans into the
  /// scanned documents library independently once quiz generation finishes.
  final bool saveScannedDocuments;

  /// A whole group, used when [docIds] is empty.
  final String? sourceGroupId;

  /// Pasted notes.
  final String? sourceText;

  /// Append to this deck instead of creating one.
  final String? targetDeckId;

  bool get usesPages =>
      docIds.isNotEmpty ||
      tempImagePaths.isNotEmpty ||
      (sourceGroupId != null && sourceGroupId!.trim().isNotEmpty);
}
