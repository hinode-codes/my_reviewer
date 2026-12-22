// lib/src/features/learn/transfer/quiz_json_dtos.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';

part 'quiz_json_dtos.g.dart';

@JsonSerializable(checked: true, explicitToJson: true, includeIfNull: false)
class QuizBundleDto {
  const QuizBundleDto({
    this.format = QuizJsonSchema.formatId,
    this.version = QuizJsonSchema.currentVersion,
    this.exportedAt,
    this.decks = const [],
    this.questions = const [],
  });

  factory QuizBundleDto.fromJson(Map<String, dynamic> json) =>
      _$QuizBundleDtoFromJson(json);

  final String format;
  final int version;
  final DateTime? exportedAt;
  final List<QuizDeckDto> decks;
  final List<QuizQuestionDto> questions;

  Map<String, dynamic> toJson() => _$QuizBundleDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true, includeIfNull: false)
class QuizDeckDto {
  const QuizDeckDto({
    required this.name,
    this.description,
    this.cover,
    this.questions = const [],
  });

  factory QuizDeckDto.fromJson(Map<String, dynamic> json) =>
      _$QuizDeckDtoFromJson(json);

  factory QuizDeckDto.fromDomain(
    QuizDeck deck,
    List<QuizQuestion> questions, {
    Map<String, String> categoryNamesById = const {},
  }) {
    final cover = deck.cover;
    final trimmedDescription = deck.description?.trim();

    return QuizDeckDto(
      name: deck.name,
      description: (trimmedDescription == null || trimmedDescription.isEmpty)
          ? null
          : trimmedDescription,
      // Only icon covers are portable across devices; local image paths are omitted.
      cover: (cover != null && cover.kind == DeckCoverKind.icon)
          ? DeckCoverDto(kind: cover.kind, reference: cover.reference)
          : null,
      questions: [
        for (final q in questions)
          QuizQuestionDto.fromDomain(q, categoryNamesById: categoryNamesById),
      ],
    );
  }

  final String name;
  final String? description;
  final DeckCoverDto? cover;
  final List<QuizQuestionDto> questions;

  Map<String, dynamic> toJson() => _$QuizDeckDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true, includeIfNull: false)
class DeckCoverDto {
  const DeckCoverDto({required this.kind, required this.reference});

  factory DeckCoverDto.fromJson(Map<String, dynamic> json) =>
      _$DeckCoverDtoFromJson(json);

  final DeckCoverKind kind;
  final String reference;

  Map<String, dynamic> toJson() => _$DeckCoverDtoToJson(this);
}

@JsonSerializable(checked: true, explicitToJson: true, includeIfNull: false)
class QuizQuestionDto {
  const QuizQuestionDto({
    this.kind = QuestionKind.multipleChoice,
    this.difficulty = QuestionDifficulty.medium,
    this.category,
    required this.prompt,
    this.explanation,
    required this.options,
  });

  static String? _normalizeBlankLabel(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  factory QuizQuestionDto.fromJson(Map<String, dynamic> json) =>
      _$QuizQuestionDtoFromJson(json);

  factory QuizQuestionDto.fromDomain(
    QuizQuestion question, {
    Map<String, String> categoryNamesById = const {},
  }) {
    final rawCategory = question.categoryId != null
        ? categoryNamesById[question.categoryId!]?.trim()
        : null;
    final trimmedExplanation = question.explanation?.trim();

    final orderedOptions = [...question.options]
      ..sort((a, b) => a.position.compareTo(b.position));

    return QuizQuestionDto(
      kind: question.kind,
      difficulty: question.difficulty,
      category: (rawCategory == null || rawCategory.isEmpty)
          ? null
          : rawCategory,
      prompt: question.prompt,
      explanation: (trimmedExplanation == null || trimmedExplanation.isEmpty)
          ? null
          : trimmedExplanation,
      options: [
        for (final option in orderedOptions)
          QuestionOptionDto(
            label: option.label,
            isCorrect: option.isCorrect,
            blankLabel: question.kind == QuestionKind.fillInTheBlank
                ? _normalizeBlankLabel(option.blankLabel)
                : null,
          ),
      ],
    );
  }

  final QuestionKind kind;
  final QuestionDifficulty difficulty;
  final String? category;
  final String prompt;
  final String? explanation;
  final List<QuestionOptionDto> options;

  Map<String, dynamic> toJson() => _$QuizQuestionDtoToJson(this);

  ImportedQuestionItem toImportedItem() {
    final trimmedExplanation = explanation?.trim();
    final trimmedCategory = category?.trim();

    return ImportedQuestionItem(
      categoryName: (trimmedCategory == null || trimmedCategory.isEmpty)
          ? null
          : trimmedCategory,
      draft: QuestionDraft(
        kind: kind,
        difficulty: difficulty,
        origin: QuestionOrigin.imported,
        prompt: prompt.trim(),
        explanation: (trimmedExplanation == null || trimmedExplanation.isEmpty)
            ? null
            : trimmedExplanation,
        options: [
          for (final option in options)
            (
              label: option.label.trim(),
              role: option.isCorrect
                  ? OptionRole.correct
                  : OptionRole.distractor,
              blankLabel: kind == QuestionKind.fillInTheBlank
                  ? _normalizeBlankLabel(option.blankLabel)
                  : null,
            ),
        ],
      ),
    );
  }
}

@JsonSerializable(checked: true, explicitToJson: true, includeIfNull: false)
class QuestionOptionDto {
  const QuestionOptionDto({
    required this.label,
    this.isCorrect = false,
    this.blankLabel,
  });

  factory QuestionOptionDto.fromJson(Map<String, dynamic> json) =>
      _$QuestionOptionDtoFromJson(json);

  final String label;
  final bool isCorrect;
  final String? blankLabel;

  Map<String, dynamic> toJson() => _$QuestionOptionDtoToJson(this);
}
