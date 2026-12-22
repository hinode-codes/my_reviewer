import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/models/question_constraints.dart';
import 'package:my_reviewer/src/features/learn/models/question_dedupe_key.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

class QuestionOption {
  const QuestionOption({
    required this.id,
    required this.questionId,
    required this.position,
    required this.label,
    required this.role,
    this.blankLabel,
  });

  final String id;
  final String questionId;
  final int position;
  final String label;
  final OptionRole role;
  final String? blankLabel;

  bool get isCorrect => role == OptionRole.correct;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          questionId == other.questionId &&
          position == other.position &&
          label == other.label &&
          role == other.role &&
          blankLabel == other.blankLabel;

  @override
  int get hashCode =>
      Object.hash(id, questionId, position, label, role, blankLabel);
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    this.categoryId,
    this.sourceDocId,
    required this.kind,
    required this.difficulty,
    required this.origin,
    required this.prompt,
    this.explanation,
    required this.dedupeKey,
    required this.createdAt,
    required this.updatedAt,
    required this.options,
  });

  final String id;
  final String? categoryId;
  final String? sourceDocId;
  final QuestionKind kind;
  final QuestionDifficulty difficulty;
  final QuestionOrigin origin;
  final String prompt;
  final String? explanation;
  final String dedupeKey;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<QuestionOption> options;

  /// Only meaningful for single-answer kinds. Use [correctOptions] for
  /// [QuestionKind.fillInTheBlank].
  QuestionOption get correctOption =>
      options.firstWhere((o) => o.role == OptionRole.correct);

  List<QuestionOption> get correctOptions =>
      options.where((o) => o.role == OptionRole.correct).toList();

  List<QuestionOption> get distractors =>
      options.where((o) => o.role == OptionRole.distractor).toList();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizQuestion &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          categoryId == other.categoryId &&
          sourceDocId == other.sourceDocId &&
          kind == other.kind &&
          difficulty == other.difficulty &&
          origin == other.origin &&
          prompt == other.prompt &&
          explanation == other.explanation &&
          dedupeKey == other.dedupeKey &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          listEquals(options, other.options);

  @override
  int get hashCode => Object.hash(
    id,
    categoryId,
    sourceDocId,
    kind,
    difficulty,
    origin,
    prompt,
    explanation,
    dedupeKey,
    createdAt,
    updatedAt,
    Object.hashAll(options),
  );
}

/// Unpersisted input payload for creating or updating a [QuizQuestion].
class QuestionDraft {
  const QuestionDraft({
    this.categoryId,
    this.sourceDocId,
    required this.kind,
    this.difficulty = QuestionDifficulty.medium,
    required this.origin,
    required this.prompt,
    this.explanation,
    required this.options,
  });

  final String? categoryId;
  final String? sourceDocId;
  final QuestionKind kind;
  final QuestionDifficulty difficulty;
  final QuestionOrigin origin;
  final String prompt;
  final String? explanation;
  final List<NewOption> options;
  String get dedupeKey =>
      QuestionDedupeKey.build(kind: kind, prompt: prompt, options: options);

  /// Validates invariants before persistence (works in both debug and release).
  void validate() {
    if (prompt.trim().isEmpty) {
      throw ArgumentError.value(prompt, 'prompt', 'Prompt cannot be empty');
    }
    if (options.any((o) => o.label.trim().isEmpty)) {
      throw ArgumentError.value(
        options,
        'options',
        'Option labels cannot be empty',
      );
    }

    final correctCount = options
        .where((o) => o.role == OptionRole.correct)
        .length;

    switch (kind) {
      case QuestionKind.multipleChoice:
        if (correctCount != QuestionConstraints.correctOptionCount) {
          throw ArgumentError.value(
            options,
            'options',
            'Multiple-choice questions require exactly ${QuestionConstraints.correctOptionCount} correct option (got $correctCount)',
          );
        }
        if (options.length < QuestionConstraints.minMultipleChoiceOptionCount) {
          throw ArgumentError.value(
            options,
            'options',
            'Multiple-choice questions require at least ${QuestionConstraints.minMultipleChoiceOptionCount} options',
          );
        }
      case QuestionKind.trueFalse:
        if (correctCount != QuestionConstraints.correctOptionCount) {
          throw ArgumentError.value(
            options,
            'options',
            'True/false questions require exactly ${QuestionConstraints.correctOptionCount} correct option (got $correctCount)',
          );
        }
        if (options.length != QuestionConstraints.trueFalseOptionCount) {
          throw ArgumentError.value(
            options,
            'options',
            'True/false questions require exactly ${QuestionConstraints.trueFalseOptionCount} options (got ${options.length})',
          );
        }
      case QuestionKind.identification:
        if (options.length != QuestionConstraints.identificationOptionCount ||
            correctCount != QuestionConstraints.correctOptionCount) {
          throw ArgumentError.value(
            options,
            'options',
            'Identification questions require exactly ${QuestionConstraints.identificationOptionCount} correct option and no distractors (got ${options.length} options, $correctCount correct)',
          );
        }
      case QuestionKind.fillInTheBlank:
        if (options.length < QuestionConstraints.minFillInTheBlankOptionCount) {
          throw ArgumentError.value(
            options,
            'options',
            'Fill-in-the-blank questions require at least ${QuestionConstraints.minFillInTheBlankOptionCount} blank',
          );
        }
        if (correctCount != options.length) {
          throw ArgumentError.value(
            options,
            'options',
            'Fill-in-the-blank questions cannot include distractors (all options must be correct)',
          );
        }
    }
  }
}
