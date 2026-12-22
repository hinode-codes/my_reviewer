// db/models/attempts_db_model.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/question_options_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/models/id_metadata_mixin.dart';

@TableIndex(name: 'attempts_started_at_idx', columns: {#startedAt})
@TableIndex(name: 'attempts_deck_idx', columns: {#deckId})
class AttemptsDbModel extends Table with IdMetadataMixin {
  /// Null once the deck is deleted; the history stays.
  TextColumn get deckId => text().nullable().references(
    DecksDbModel,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get mode => textEnum<AttemptMode>()();
  TextColumn get status => textEnum<AttemptStatus>().withDefault(
    Constant(AttemptStatus.inProgress.name),
  )();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();

  /// Offset from UTC when the attempt started. Calendar days are computed
  /// from it, so past days never move when the timezone does.
  IntColumn get utcOffsetMinutes => integer()();

  /// JSON-encoded ordered list of question IDs queued when the attempt started.
  /// Defaults to '[]' for legacy rows and modes without a fixed queue.
  TextColumn get questionIdsJson => text().withDefault(const Constant('[]'))();
}

@TableIndex(name: 'attempt_answers_question_idx', columns: {#questionId})
class AttemptAnswersDbModel extends Table with IdMetadataMixin {
  TextColumn get attemptId =>
      text().references(AttemptsDbModel, #id, onDelete: KeyAction.cascade)();
  // Nullable and setNull: deleting a question must not erase the days
  // the user practised.
  TextColumn get questionId => text().nullable().references(
    QuestionsDbModel,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get selectedOptionId => text().nullable().references(
    QuestionOptionsDbModel,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get outcome => textEnum<AnswerOutcome>()();
  IntColumn get timeMs => integer().withDefault(const Constant(0))();
  DateTimeColumn get answeredAt => dateTime()();

  TextColumn get textAnswer => text().nullable()();
  TextColumn get blankAnswersJson => text().nullable()();

  /// One answer per question per attempt. Repeating a flashcard in the same
  /// session is UI state, not another row.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {attemptId, questionId},
  ];
}
