// lib/src/features/learn/models/quiz_generation_job_payload.dart
import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

part 'quiz_generation_job_payload.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class QuizGenerationJobPayload {
  const QuizGenerationJobPayload({
    this.docIds = const [],
    this.tempImagePaths = const [],
    this.saveScannedDocuments = false,
    this.sourceGroupId,
    this.sourceText,
    this.preferTranscriptions = true,
    this.questionCount = 10,
    this.allowedKinds = const [
      QuestionKind.multipleChoice,
      QuestionKind.trueFalse,
    ],
    this.difficulty,
    this.deckName,
    this.deckDescription,
    this.targetDeckId,
    this.categoryName,
    this.customInstructions,
  });

  factory QuizGenerationJobPayload.fromJson(Map<String, dynamic> json) =>
      _$QuizGenerationJobPayloadFromJson(json);

  factory QuizGenerationJobPayload.fromRawJson(String raw) =>
      QuizGenerationJobPayload.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );

  /// Specific scanned page IDs to generate questions from.
  final List<String> docIds;

  /// Temporary scanned image paths from quick scan. Downscaled right before
  /// quiz generation runs.
  final List<String> tempImagePaths;

  /// When `true` and [tempImagePaths] is non-empty, save these scans into the
  /// scanned documents library independently after quiz generation finishes.
  final bool saveScannedDocuments;

  /// Optional scanned document group ID. If [docIds] is empty, all pages in
  /// this group are used in page order.
  final String? sourceGroupId;

  /// Optional freeform/pasted study notes. Can be combined with scanned pages
  /// or used standalone.
  final String? sourceText;

  /// When `true` (default), pages that already have a saved transcription
  /// send extracted plain text instead of re-uploading page images; any
  /// untranscribed pages automatically fall back to compressed page images.
  final bool preferTranscriptions;

  final int questionCount;
  final List<QuestionKind> allowedKinds;
  final QuestionDifficulty? difficulty;

  /// Name for a newly created deck when [targetDeckId] is null.
  final String? deckName;
  final String? deckDescription;

  /// When non-null, generated questions are appended to this deck instead of
  /// creating a new deck.
  final String? targetDeckId;

  /// Optional category name applied to generated questions.
  final String? categoryName;

  /// Optional focus prompt (e.g., "Focus on formulas and clinical definitions").
  final String? customInstructions;

  bool get hasAnySource =>
      docIds.isNotEmpty ||
      tempImagePaths.isNotEmpty ||
      (sourceGroupId != null && sourceGroupId!.trim().isNotEmpty) ||
      (sourceText != null && sourceText!.trim().isNotEmpty);

  Map<String, dynamic> toJson() => _$QuizGenerationJobPayloadToJson(this);

  String toRawJson() => jsonEncode(toJson());
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class QuizGenerationJobResult {
  const QuizGenerationJobResult({
    this.deckId,
    this.deckName,
    required this.questionsCreated,
    required this.questionsDeduplicated,
    required this.questionIds,
    this.savedDocuments = false,
    this.savedGroupId,
    this.savedGroupName,
    this.saveDocumentsError,
  });

  factory QuizGenerationJobResult.fromJson(Map<String, dynamic> json) =>
      _$QuizGenerationJobResultFromJson(json);

  factory QuizGenerationJobResult.fromRawJson(String raw) =>
      QuizGenerationJobResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  final String? deckId;
  final String? deckName;
  final int questionsCreated;
  final int questionsDeduplicated;
  final List<String> questionIds;
  final bool savedDocuments;
  final String? savedGroupId;
  final String? savedGroupName;
  final String? saveDocumentsError;

  Map<String, dynamic> toJson() => _$QuizGenerationJobResultToJson(this);

  String toRawJson() => jsonEncode(toJson());
}
