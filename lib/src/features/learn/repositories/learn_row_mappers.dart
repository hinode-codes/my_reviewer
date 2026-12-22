import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_activity_dao.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

// ---- Categories ------------------------------------------------------------

extension QuizCategoryRowMapper on QuizCategoriesDbModelData {
  QuizCategory toDomain() => QuizCategory(
    id: id,
    name: name,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension AttemptHeaderRowMapper on AttemptHeaderRow {
  AttemptHeader toDomain() => AttemptHeader(
    attemptId: attemptId,
    deckId: deckId,
    deckName: deckName,
    startedAt: startedAt,
    finishedAt: finishedAt,
  );
}

extension AttemptAnswerDetailRowMapper on AttemptAnswerDetailRow {
  AttemptAnswerDetail toDomain() => AttemptAnswerDetail(
    answerId: answerId,
    questionId: questionId,
    selectedOptionId: selectedOptionId,
    outcome: outcome,
    timeMs: timeMs,
    answeredAt: answeredAt,
    prompt: prompt,
    explanation: explanation,
    kind: kind,
    difficulty: difficulty,
    categoryId: categoryId,
    categoryName: categoryName,
    textAnswer: textAnswer,
    blankAnswersJson: blankAnswersJson,
  );
}

extension AttemptQuestionOptionRowMapper on AttemptQuestionOptionRow {
  AttemptQuestionOption toDomain() => AttemptQuestionOption(
    optionId: optionId,
    questionId: questionId,
    position: position,
    label: label,
    role: role,
    blankLabel: blankLabel,
  );
}

extension CategoryOutcomeRowMapper on CategoryOutcomeRow {
  CategoryOutcomeStats toDomain() => CategoryOutcomeStats(
    categoryId: categoryId,
    categoryName: categoryName,
    correct: correct,
    incorrect: incorrect,
    skipped: skipped,
  );
}

extension DifficultyOutcomeRowMapper on DifficultyOutcomeRow {
  DifficultyOutcomeStats toDomain() => DifficultyOutcomeStats(
    difficulty: difficulty,
    correct: correct,
    incorrect: incorrect,
    skipped: skipped,
  );
}

extension CompletedQuizAttemptRowMapper on CompletedQuizAttemptRow {
  CompletedQuizAttemptRecord toDomain() => CompletedQuizAttemptRecord(
    attemptId: attemptId,
    deckId: deckId,
    deckName: deckName,
    startedAt: startedAt,
    finishedAt: finishedAt,
    questionCount: questionCount,
    correctCount: correct,
    incorrectCount: incorrect,
    skippedCount: skipped,
    timeMs: timeMs,
  );
}
// ---- Questions & Options ---------------------------------------------------

extension QuestionOptionRowMapper on QuestionOptionsDbModelData {
  QuestionOption toDomain() => QuestionOption(
    id: id,
    questionId: questionId,
    position: position,
    label: label,
    role: role,
    blankLabel: blankLabel,
  );
}

extension QuestionRowMapper on QuestionsDbModelData {
  QuizQuestion toDomain(List<QuestionOptionsDbModelData> optionRows) {
    final mappedOptions = [for (final row in optionRows) row.toDomain()]
      ..sort((a, b) => a.position.compareTo(b.position));

    return QuizQuestion(
      id: id,
      categoryId: categoryId,
      sourceDocId: sourceDocId,
      kind: kind,
      difficulty: difficulty,
      origin: origin,
      prompt: prompt,
      explanation: explanation,
      dedupeKey: dedupeKey,
      createdAt: createdAt,
      updatedAt: updatedAt,
      options: List.unmodifiable(mappedOptions),
    );
  }
}

extension QuestionRowListMapper on Iterable<QuestionsDbModelData> {
  /// Composes question rows with a flat list of option rows in one pass.
  List<QuizQuestion> toDomainList(
    Iterable<QuestionOptionsDbModelData> allOptionRows,
  ) {
    final optionsByQuestionId = <String, List<QuestionOptionsDbModelData>>{};
    for (final option in allOptionRows) {
      (optionsByQuestionId[option.questionId] ??= []).add(option);
    }

    return [
      for (final question in this)
        question.toDomain(optionsByQuestionId[question.id] ?? const []),
    ];
  }
}

extension QuestionDraftCompanionMapper on QuestionDraft {
  QuestionsDbModelCompanion toInsertCompanion({required String id}) {
    final trimmedExplanation = explanation?.trim();
    return QuestionsDbModelCompanion.insert(
      id: Value(id),
      categoryId: Value(categoryId),
      sourceDocId: Value(sourceDocId),
      kind: kind,
      difficulty: Value(difficulty),
      origin: origin,
      prompt: prompt.trim(),
      explanation: Value(
        (trimmedExplanation == null || trimmedExplanation.isEmpty)
            ? null
            : trimmedExplanation,
      ),
      dedupeKey: dedupeKey,
    );
  }

  QuestionsDbModelCompanion toUpdateCompanion() {
    final trimmedExplanation = explanation?.trim();
    return QuestionsDbModelCompanion(
      categoryId: Value(categoryId),
      sourceDocId: Value(sourceDocId),
      kind: Value(kind),
      difficulty: Value(difficulty),
      origin: Value(origin),
      prompt: Value(prompt.trim()),
      explanation: Value(
        (trimmedExplanation == null || trimmedExplanation.isEmpty)
            ? null
            : trimmedExplanation,
      ),
      dedupeKey: Value(dedupeKey),
    );
  }
}

// ---- Decks & Covers --------------------------------------------------------

extension DeckCoverRowMapper on DeckCoversDbModelData {
  DeckCover toDomain() => DeckCover(kind: kind, reference: reference);
}

extension DeckRowMapper on DecksDbModelData {
  QuizDeck toDomain({DeckCoversDbModelData? coverRow}) => QuizDeck(
    id: id,
    name: name,
    description: description,
    origin: origin,
    createdAt: createdAt,
    updatedAt: updatedAt,
    cover: coverRow?.toDomain(),
  );
}

extension DeckListItemMapper on DeckListItem {
  DeckSummary toDomain() => DeckSummary(
    deck: deck.toDomain(coverRow: cover),
    questionCount: questionCount,
    lastAttemptAt: lastAttemptAt,
  );
}

// ---- Attempts & Answers ----------------------------------------------------

extension AttemptRowMapper on AttemptsDbModelData {
  QuizAttempt toDomain() => QuizAttempt(
    id: id,
    deckId: deckId,
    mode: mode,
    status: status,
    startedAt: startedAt,
    finishedAt: finishedAt,
    utcOffsetMinutes: utcOffsetMinutes,
  );
}

extension AttemptAnswerRowMapper on AttemptAnswersDbModelData {
  AttemptAnswer toDomain() => AttemptAnswer(
    id: id,
    attemptId: attemptId,
    questionId: questionId,
    selectedOptionId: selectedOptionId,
    outcome: outcome,
    timeMs: timeMs,
    answeredAt: answeredAt,
    textAnswer: textAnswer,
    blankAnswersJson: blankAnswersJson,
  );
}

// ---- Activity & Insights ---------------------------------------------------

extension DayActivityMapper on DayActivity {
  DailyQuizActivity toDomain() => DailyQuizActivity(
    day: day,
    answered: answered,
    correct: correct,
    incorrect: incorrect,
    skipped: skipped,
    timeMs: timeMs,
  );
}

extension AttemptDaySummaryMapper on AttemptDaySummary {
  AttemptDayEntry toDomain() => AttemptDayEntry(
    attempt: attempt.toDomain(),
    deck: deck?.toDomain(),
    answered: answered,
    correct: correct,
    incorrect: incorrect,
    skipped: skipped,
    timeMs: timeMs,
  );
}

extension CategoryAccuracyMapper on CategoryAccuracy {
  CategoryPerformance toDomain() => CategoryPerformance(
    categoryId: categoryId,
    categoryName: categoryName,
    answered: answered,
    correct: correct,
    incorrect: incorrect,
    skipped: skipped,
  );
}

extension MissedQuestionMapper on MissedQuestion {
  MostMissedQuestion toDomain() => MostMissedQuestion(
    questionId: questionId,
    prompt: prompt,
    missCount: missCount,
  );
}
