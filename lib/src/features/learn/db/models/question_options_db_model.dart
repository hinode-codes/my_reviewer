// db/models/question_options_db_model.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/models/id_metadata_mixin.dart';

class QuestionOptionsDbModel extends Table with IdMetadataMixin {
  TextColumn get questionId =>
      text().references(QuestionsDbModel, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  // Not `text`: that would shadow the text() column builder in this class.
  TextColumn get label => text()();
  TextColumn get role => textEnum<OptionRole>()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {questionId, position},
  ];
}
