import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/quiz_categories_db_model.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/models/scanned_documents_db_model.dart';
import 'package:my_reviewer/src/shared/db/models/date_metadata_mixin.dart';
import 'package:my_reviewer/src/shared/db/models/id_metadata_mixin.dart';

@TableIndex(name: 'questions_category_idx', columns: {#categoryId})
@TableIndex(name: 'questions_source_doc_idx', columns: {#sourceDocId})
class QuestionsDbModel extends Table with IdMetadataMixin, DateMetadataMixin {
  TextColumn get categoryId => text().nullable().references(
    QuizCategoriesDbModel,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Only provenance for generated questions. Deleting the page keeps the question.
  TextColumn get sourceDocId => text().nullable().references(
    ScannedDocumentsDbModel,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get kind => textEnum<QuestionKind>()();
  TextColumn get difficulty => textEnum<QuestionDifficulty>().withDefault(
    Constant(QuestionDifficulty.medium.name),
  )();
  TextColumn get origin => textEnum<QuestionOrigin>()();
  TextColumn get prompt => text()();
  TextColumn get explanation => text().nullable()();

  /// Normalized prompt + options (see QuestionDedupeKey). Unique, so
  /// importing or generating the same question twice cannot duplicate it.
  TextColumn get dedupeKey => text().unique()();
}
