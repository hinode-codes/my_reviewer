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
import 'package:path_provider/path_provider.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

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
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await createQuizIndexes(this);
    },
    onUpgrade: (m, from, to) async {
      if (from < 3) {
        await createQuizSchema(m, this);
      }
      if (from < 4) {
        await m.addColumn(jobsDbModel, jobsDbModel.type);
        await m.createIndex(
          Index(
            'jobs_type_status_idx',
            'CREATE INDEX IF NOT EXISTS jobs_type_status_idx '
                'ON jobs_db_model (type, status, created_at)',
          ),
        );
      }
      if (from < 6) {
        await m.addColumn(jobsDbModel, jobsDbModel.finalOutput);
      }
      if (from < 7) {
        await m.createTable(questionSrsDbModel);
      }
    },
  );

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
}
