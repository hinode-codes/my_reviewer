import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:my_reviewer/src/features/learn/db/dao/deck_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/question_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/question_srs_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_activity_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_attempt_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_category_dao.dart';
import 'package:my_reviewer/src/features/learn/db/models/attempts_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/question_options_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/question_srs_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/quiz_categories_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_schema.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_groups_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/models/scanned_document_groups_db_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/models/scanned_document_transcriptions_db_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/models/scanned_documents_db_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/views/scanned_document_group_count.dart';
import 'package:my_reviewer/src/shared/db/dao/jobs_dao.dart';
import 'package:my_reviewer/src/shared/db/models/folders_db_model.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    ScannedDocumentGroupsDbModel,
    ScannedDocumentsDbModel,
    ScannedDocumentTranscriptionsDbModel,
    JobsDbModel,
    FoldersDbModel,
    QuizCategoriesDbModel,
    QuestionsDbModel,
    QuestionOptionsDbModel,
    DecksDbModel,
    DeckCoversDbModel,
    DeckQuestionsDbModel,
    AttemptsDbModel,
    AttemptAnswersDbModel,
    QuestionSrsDbModel,
    DeckSourceDocumentsDbModel,
  ],
  daos: [
    ScannedDocumentGroupsDao,
    ScannedDocumentDao,
    ScannedDocumentTranscriptionDao,
    JobDao,
    QuizCategoryDao,
    QuestionDao,
    DeckDao,
    QuizAttemptDao,
    QuizActivityDao,
    QuestionSrsDao,
  ],
  views: [ScannedDocumentGroupCount],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'my_reviewer',
      native: DriftNativeOptions(
        databaseDirectory: getApplicationDocumentsDirectory,
        shareAcrossIsolates: true,
        setup: (database) {
          database.execute('PRAGMA journal_mode = WAL;');
          database.execute('PRAGMA busy_timeout = 5000;');
          database.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await createQuizIndexes(this);
      await m.createIndex(
        Index(
          'jobs_type_status_idx',
          'CREATE INDEX IF NOT EXISTS jobs_type_status_idx '
              'ON jobs_db_model (type, status, created_at)',
        ),
      );
      await _createDeckSourceDocumentsIndex(m);
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(deckSourceDocumentsDbModel);
        await _createDeckSourceDocumentsIndex(m);
        // Inner-join ScannedDocumentsDbModel so orphaned legacy sourceDocIds
        // do not trip PRAGMA foreign_keys = ON during backfill.
        await customStatement(
          'INSERT OR IGNORE INTO ${deckSourceDocumentsDbModel.actualTableName} '
          '(${deckSourceDocumentsDbModel.deckId.name}, '
          '${deckSourceDocumentsDbModel.docId.name}) '
          'SELECT DISTINCT '
          'dq.${deckQuestionsDbModel.deckId.name}, '
          'q.${questionsDbModel.sourceDocId.name} '
          'FROM ${deckQuestionsDbModel.actualTableName} dq '
          'INNER JOIN ${questionsDbModel.actualTableName} q '
          'ON q.${questionsDbModel.id.name} = dq.${deckQuestionsDbModel.questionId.name} '
          'INNER JOIN ${scannedDocumentsDbModel.actualTableName} d '
          'ON d.${scannedDocumentsDbModel.id.name} = q.${questionsDbModel.sourceDocId.name} '
          'WHERE q.${questionsDbModel.sourceDocId.name} IS NOT NULL',
        );
      }

      if (from < 4) {
        await customStatement(
          'DROP INDEX IF EXISTS ${QuizIndexNames.oneCorrectOption}',
        );
        await m.addColumn(
          questionOptionsDbModel,
          questionOptionsDbModel.blankLabel,
        );
        await m.addColumn(
          attemptAnswersDbModel,
          attemptAnswersDbModel.textAnswer,
        );
        await m.addColumn(
          attemptAnswersDbModel,
          attemptAnswersDbModel.blankAnswersJson,
        );
      }
    },
  );

  Future<void> _createDeckSourceDocumentsIndex(Migrator m) {
    final table = deckSourceDocumentsDbModel.actualTableName;
    final docIdCol = deckSourceDocumentsDbModel.docId.name;
    return m.createIndex(
      Index(
        'deck_source_documents_doc_id_idx',
        'CREATE INDEX IF NOT EXISTS deck_source_documents_doc_id_idx '
            'ON $table ($docIdCol)',
      ),
    );
  }
}
