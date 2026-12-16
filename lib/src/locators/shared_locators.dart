import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:my_reviewer/src/features/learn/db/dao/deck_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/question_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_activity_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_attempt_dao.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_category_dao.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_srs_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_attempt_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_loader.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_transfer_service.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_groups_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/local_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/local_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/local_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/local_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/db/dao/jobs_dao.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/local_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/local_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/storage/disk_file_storage_service.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

void setupCoreLocators(GetIt getIt, {bool isBackgroundIsolate = false}) {
  WidgetsFlutterBinding.ensureInitialized();
  LocaleSettings.useDeviceLocale();

  getIt.registerSingletonAsync<IFileStorageService>(
    () => DiskFileStorageService.create(),
  );
  getIt.registerLazySingleton<GroupStorageLayout>(
    () => GroupStorageLayout(getIt<IFileStorageService>()),
  );
  getIt.registerSingletonAsync<AppSettingsService>(() async {
    final settings = AppSettingsService();
    await settings.initialize();
    return settings;
  });

  getIt.registerSingletonWithDependencies<QuestionSrsRepository>(
    () => QuestionSrsRepository(
      getIt<AppDatabase>().questionSrsDao,
      getIt<AppSettingsService>(),
    ),
    dependsOn: [AppSettingsService],
  );
  // --- Database & DAOs ---
  getIt.registerLazySingleton<AppDatabase>(
    () => AppDatabase(),
    dispose: (db) => db.close(),
  );
  getIt.registerLazySingleton<ScannedDocumentDao>(
    () => ScannedDocumentDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ScannedDocumentGroupsDao>(
    () => ScannedDocumentGroupsDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ScannedDocumentTranscriptionDao>(
    () => ScannedDocumentTranscriptionDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<JobDao>(() => JobDao(getIt<AppDatabase>()));

  getIt.registerLazySingleton<IJobReadRepository>(
    () => LocalJobReadRepository(dao: getIt<JobDao>()),
  );
  getIt.registerLazySingleton<IJobWriteRepository>(
    () =>
        LocalJobWriteRepository(db: getIt<AppDatabase>(), dao: getIt<JobDao>()),
  );

  getIt.registerLazySingleton<ITranscriptionReadRepository>(
    () => LocalTranscriptionReadRepository(
      dao: getIt<ScannedDocumentTranscriptionDao>(),
    ),
  );

  getIt.registerLazySingleton<ITranscriptionWriteRepository>(() {
    return LocalTranscriptionWriteRepository(
      db: getIt<AppDatabase>(),
      dao: getIt<ScannedDocumentTranscriptionDao>(),
      docsDao: getIt<ScannedDocumentDao>(),
      storageService: getIt<IFileStorageService>(),
    );
  });

  getIt.registerLazySingleton<IScannedDocumentReadRepository>(
    () => LocalScannedDocumentReadRepository(
      groupsDao: getIt<ScannedDocumentGroupsDao>(),
      docsDao: getIt<ScannedDocumentDao>(),
    ),
  );

  getIt.registerLazySingleton<IScannedDocumentWriteRepository>(() {
    return LocalScannedDocumentWriteRepository(
      db: getIt<AppDatabase>(),
      groupsDao: getIt<ScannedDocumentGroupsDao>(),
      docsDao: getIt<ScannedDocumentDao>(),
      transcriptionDao: getIt<ScannedDocumentTranscriptionDao>(),
      storageService: getIt<IFileStorageService>(),
    );
  });

  // Add to setupCoreLocators (lib/src/locators/shared_locators.dart)
  getIt.registerLazySingleton<QuizCategoryDao>(
    () => QuizCategoryDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<QuestionDao>(
    () => QuestionDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<DeckDao>(() => DeckDao(getIt<AppDatabase>()));
  getIt.registerLazySingleton<QuizAttemptDao>(
    () => QuizAttemptDao(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<QuizActivityDao>(
    () => QuizActivityDao(getIt<AppDatabase>()),
  );

  getIt.registerLazySingleton<QuizCategoryRepository>(
    () => QuizCategoryRepository(getIt<QuizCategoryDao>()),
  );
  getIt.registerLazySingleton<QuestionRepository>(
    () => QuestionRepository(getIt<QuestionDao>()),
  );
  getIt.registerLazySingleton<DeckRepository>(
    () => DeckRepository(getIt<DeckDao>()),
  );
  getIt.registerLazySingleton<QuizAttemptRepository>(
    () => QuizAttemptRepository(getIt<QuizAttemptDao>()),
  );
  getIt.registerLazySingleton<QuizActivityRepository>(
    () => QuizActivityRepository(
      getIt<QuizActivityDao>(),
      getIt<QuestionRepository>(),
    ),
  );
  getIt.registerLazySingleton<QuizTransferService>(
    () => QuizTransferService(
      deckRepository: getIt<DeckRepository>(),
      questionRepository: getIt<QuestionRepository>(),
      categoryRepository: getIt<QuizCategoryRepository>(),
    ),
  );
  getIt.registerLazySingleton<QuizSourceLoader>(
    () => QuizSourceLoader(
      documentDao: getIt<ScannedDocumentDao>(),
      transcriptionDao: getIt<ScannedDocumentTranscriptionDao>(),
      storageLayout: getIt<GroupStorageLayout>(),
      storageService: getIt<IFileStorageService>(),
    ),
  );
}
