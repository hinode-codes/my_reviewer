import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

abstract final class QuizIndexNames {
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
  // At most one correct option per question. A future multi-answer kind
  // would drop this index.
  await db.customStatement(
    'CREATE UNIQUE INDEX IF NOT EXISTS ${QuizIndexNames.oneCorrectOption} '
    'ON ${db.questionOptionsDbModel.actualTableName} (question_id) '
    "WHERE role = '${OptionRole.correct.name}'",
  );
}
