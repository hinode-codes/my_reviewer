import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

@DataClassName('QuestionSrsDbModelData')
class QuestionSrsDbModel extends Table {
  @override
  String get tableName => 'question_srs';

  TextColumn get questionId =>
      text().references(QuestionsDbModel, #id, onDelete: KeyAction.cascade)();

  IntColumn get state => intEnum<SrsCardState>()();

  IntColumn get repetitions => integer().withDefault(const Constant(0))();

  /// Current scheduled interval in minutes (supports <1d learning steps and
  /// multi-day intervals in a single column).
  IntColumn get intervalMinutes => integer().withDefault(const Constant(0))();

  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();

  IntColumn get lapses => integer().withDefault(const Constant(0))();

  DateTimeColumn get dueAt => dateTime()();

  DateTimeColumn get lastReviewedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {questionId};
}
