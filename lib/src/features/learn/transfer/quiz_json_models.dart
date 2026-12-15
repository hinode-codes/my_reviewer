// lib/src/features/learn/transfer/quiz_json_models.dart
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';

abstract final class QuizJsonSchema {
  static const String formatId = 'my_reviewer.learn';
  static const int currentVersion = 1;
}

enum ImportIssueSeverity { error, warning }

class QuizImportIssue {
  const QuizImportIssue({
    required this.severity,
    required this.path,
    required this.message,
  });

  final ImportIssueSeverity severity;

  /// JSON path to the offending field (e.g. `$.decks[0].questions[2].options`).
  final String path;
  final String message;

  bool get isError => severity == ImportIssueSeverity.error;
  bool get isWarning => severity == ImportIssueSeverity.warning;

  @override
  String toString() => '[${severity.name}] $path: $message';
}

/// Validated question ready to be resolved against categories and persisted.
class ImportedQuestionItem {
  const ImportedQuestionItem({required this.draft, this.categoryName});

  final QuestionDraft draft;
  final String? categoryName;
}

/// Validated deck and its ordered questions.
class ImportedDeckItem {
  const ImportedDeckItem({
    required this.name,
    this.description,
    this.cover,
    required this.questions,
  });

  final String name;
  final String? description;
  final DeckCover? cover;
  final List<ImportedQuestionItem> questions;
}

/// Normalized, validated payload extracted from a JSON import.
class QuizImportBundle {
  const QuizImportBundle({this.decks = const [], this.questions = const []});

  final List<ImportedDeckItem> decks;

  /// Standalone questions not attached to any deck in the payload.
  final List<ImportedQuestionItem> questions;

  int get totalQuestionCount =>
      questions.length +
      decks.fold(0, (sum, deck) => sum + deck.questions.length);

  bool get isEmpty => decks.isEmpty && questions.isEmpty;
}

class QuizImportParseResult {
  const QuizImportParseResult({this.bundle, required this.issues});

  final QuizImportBundle? bundle;
  final List<QuizImportIssue> issues;

  List<QuizImportIssue> get errors =>
      issues.where((i) => i.isError).toList(growable: false);

  List<QuizImportIssue> get warnings =>
      issues.where((i) => i.isWarning).toList(growable: false);

  bool get isValid => bundle != null && errors.isEmpty;
}

class QuizImportSummary {
  const QuizImportSummary({
    required this.decksCreated,
    required this.questionsCreated,
    required this.questionsDeduplicated,
    required this.categoriesResolved,
    this.warnings = const [],
  });

  final int decksCreated;
  final int questionsCreated;
  final int questionsDeduplicated;
  final int categoriesResolved;
  final List<QuizImportIssue> warnings;
}
