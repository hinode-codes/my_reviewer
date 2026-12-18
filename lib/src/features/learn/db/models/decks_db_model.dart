// db/models/decks_db_model.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/models/scanned_documents_db_model.dart';
import 'package:my_reviewer/src/shared/db/models/date_metadata_mixin.dart';
import 'package:my_reviewer/src/shared/db/models/id_metadata_mixin.dart';
import 'package:my_reviewer/src/shared/db/models/name_metadata_mixin.dart';

class DecksDbModel extends Table
    with IdMetadataMixin, DateMetadataMixin, NameMetadataMixin {
  TextColumn get description => text().nullable()();
  TextColumn get origin => textEnum<DeckOrigin>()();
}

// db/models/deck_covers_db_model.dart
/// 0..1 per deck. No row means the default icon.
class DeckCoversDbModel extends Table {
  TextColumn get deckId =>
      text().references(DecksDbModel, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<DeckCoverKind>()();

  /// Icon key for icon, app-relative file path for image.
  TextColumn get reference => text()();

  @override
  Set<Column<Object>> get primaryKey => {deckId};
}

// db/models/deck_questions_db_model.dart
@TableIndex(name: 'deck_questions_question_idx', columns: {#questionId})
class DeckQuestionsDbModel extends Table {
  TextColumn get deckId =>
      text().references(DecksDbModel, #id, onDelete: KeyAction.cascade)();
  TextColumn get questionId =>
      text().references(QuestionsDbModel, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {deckId, questionId};
}

class DeckSourceDocumentsDbModel extends Table {
  TextColumn get deckId =>
      text().references(DecksDbModel, #id, onDelete: KeyAction.cascade)();

  TextColumn get docId => text().references(
    ScannedDocumentsDbModel,
    #id,
    onDelete: KeyAction.cascade,
  )();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {deckId, docId};
}
