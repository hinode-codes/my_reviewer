import 'package:drift/drift.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

abstract final class QuizIndexNames {
  /// Legacy index removed in schema v4 so fill-in-the-blank questions can
  /// store multiple `OptionRole.correct` rows. Kept for `onUpgrade`.
  static const oneCorrectOption = 'question_options_one_correct_idx';
}

Future<void> createQuizSchema(Migrator m, AppDatabase db) async {
  // Keep parent tables before child tables because PRAGMA foreign_keys = ON is active
  await m.createTable(db.quizCategoriesDbModel);
  await m.createTable(db.questionsDbModel);
  await m.createTable(db.questionOptionsDbModel);
  await m.createTable(db.decksDbModel);
  await m.createTable(db.deckCoversDbModel);
  await m.createTable(db.deckQuestionsDbModel);
  await m.createTable(db.attemptsDbModel);
  await m.createTable(db.attemptAnswersDbModel);

  await createQuizIndexes(db);
}

Future<void> createQuizIndexes(AppDatabase db) async {
  // Intentionally empty: question_options_one_correct_idx was removed in v4.
  // Single-correct rules for MCQ, True/False, and Identification are enforced
  // by QuestionDraft.validate.
}
