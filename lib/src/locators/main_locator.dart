// main_locator.dart
import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:my_reviewer/src/features/learn/controllers/attempt_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_detail_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/flashcard_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_creation_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_document_source_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_existing_questions_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_json_import_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_notes_source_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_quick_scan_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/i_quiz_job_queue.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_srs_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_attempt_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_job_queue.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_inspector.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/docs_main_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_edit_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/scan_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/services/i_document_scanner_service.dart';
import 'package:my_reviewer/src/features/scanned_documents/services/ml_kit_document_scanner_service.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/create_empty_group_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_documents_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_group_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_groups_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/save_and_transcribe_documents_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/update_scanned_group_use_case.dart';
import 'package:my_reviewer/src/features/settings/controllers/jobs_controller.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/services/content_archive_export_service.dart';
import 'package:my_reviewer/src/locators/shared_locators.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/export/export_service.dart';
import 'package:my_reviewer/src/shared/services/export/i_export_service.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/sound/i_sound_service.dart';
import 'package:my_reviewer/src/shared/services/sound/so_loud_sound_service.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  setupCoreLocators(getIt);

  final commander = ForegroundTaskCommander();

  commander.initCommunication();

  getIt.registerSingleton<ForegroundTaskCommander>(commander);

  getIt.registerLazySingleton<IExportService>(() {
    return ExportService();
  });
  getIt.registerLazySingletonAsync<ISoundService>(() async {
    final soLoudService = SoLoudSoundService();

    await soLoudService.initialize();

    return soLoudService;
  }, dispose: (service) => service.dispose());

  // --- Synchronous Lazy Singletons ---
  getIt.registerLazySingleton<IDocumentScannerService>(
    () => MlKitDocumentScannerService(),
  );

  // --- Use Cases ---
  getIt.registerLazySingleton<DeleteScannedGroupUseCase>(() {
    return DeleteScannedGroupUseCase(
      writeRepo: getIt<IScannedDocumentWriteRepository>(),
      jobWriteRepository: getIt<IJobWriteRepository>(),
    );
  });

  getIt.registerLazySingleton<DeleteScannedGroupsUseCase>(() {
    return DeleteScannedGroupsUseCase(getIt<DeleteScannedGroupUseCase>());
  });

  getIt.registerLazySingleton<DeleteScannedDocumentsUseCase>(() {
    return DeleteScannedDocumentsUseCase(
      readRepo: getIt<IScannedDocumentReadRepository>(),
      writeRepo: getIt<IScannedDocumentWriteRepository>(),
      jobWriteRepo: getIt<IJobWriteRepository>(),
      deleteGroup: getIt<DeleteScannedGroupUseCase>(),
    );
  });

  getIt.registerLazySingleton<UpdateScannedGroupUseCase>(() {
    return UpdateScannedGroupUseCase(
      readRepo: getIt<IScannedDocumentReadRepository>(),
      writeRepo: getIt<IScannedDocumentWriteRepository>(),
      transcriptionWriteRepo: getIt<ITranscriptionWriteRepository>(),
      jobWriteRepo: getIt<IJobWriteRepository>(),
    );
  });

  getIt.registerLazySingleton<CreateEmptyGroupUseCase>(() {
    return CreateEmptyGroupUseCase(
      writeRepo: getIt<IScannedDocumentWriteRepository>(),
    );
  });

  getIt.registerLazySingleton<SaveScannedGroupUseCase>(() {
    return SaveScannedGroupUseCase(
      readRepo: getIt<IScannedDocumentReadRepository>(),
      writeRepo: getIt<IScannedDocumentWriteRepository>(),
      jobWriteRepo: getIt<IJobWriteRepository>(),
    );
  });

  // --- Screen Controllers (Factories, disposed on route pop) ---
  getIt.registerFactory<DocsMainController>(() => DocsMainController());
  getIt.registerFactory<ScanController>(() => ScanController());

  getIt.registerFactoryParam<GroupEditController, String, void>((groupId, _) {
    return GroupEditController(groupId: groupId);
  });

  getIt.registerFactoryParam<GroupController, GroupRouteArgs, void>((args, _) {
    return GroupController(
      groupId: args.groupId,
      initialDocuments: args.initialDocuments,
    );
  });
  getIt.registerFactoryParam<PageViewerController, DocsPageViewerArgs, void>((
    args,
    _,
  ) {
    return PageViewerController(
      readRepository: getIt<IScannedDocumentReadRepository>(),
      storageService: getIt<IFileStorageService>(),
      groupId: args.groupId,
      docId: args.docId,
      loadedDocuments: args.loadedDocuments,
    );
  });

  getIt.registerFactory(() {
    return PageViewerTranscriptionController();
  });
  getIt.registerFactory<SettingsController>(() => SettingsController());
  getIt.registerFactory<JobsController>(() => JobsController());
  getIt.registerFactory<LearnMainController>(() => LearnMainController());

  getIt.registerFactoryParam<DeckDetailController, DeckDetailArgs, void>(
    (args, _) => DeckDetailController(args: args),
  );

  getIt.registerFactoryParam<DeckEditController, String, void>((deckId, _) {
    return DeckEditController(
      deckId: deckId,
      deckRepository: getIt<DeckRepository>(),
      questionRepository: getIt<QuestionRepository>(),
      categoryRepository: getIt<QuizCategoryRepository>(),
    );
  });

  getIt.registerFactory<QuestionBankController>(() {
    return QuestionBankController(
      questionRepository: getIt<QuestionRepository>(),
      categoryRepository: getIt<QuizCategoryRepository>(),
      deckRepository: getIt<DeckRepository>(),
    );
  });

  getIt.registerFactoryParam<QuestionEditController, String?, void>((
    questionId,
    _,
  ) {
    return QuestionEditController(
      questionId: questionId,
      questionRepository: getIt<QuestionRepository>(),
      categoryRepository: getIt<QuizCategoryRepository>(),
    );
  });

  // --- Quiz create flow (factories, disposed with their route) ---
  // `String?` is the deck being appended to; null means a brand-new deck.
  // QuizGenerationConfigController is built in the route instead: it needs a
  // runtime source, question count and deck name, and resolves its queue and
  // inspector from getIt itself.
  getIt.registerFactoryParam<QuizCreationSessionController, String?, void>(
    (targetDeckId, _) =>
        QuizCreationSessionController(targetDeckId: targetDeckId),
  );
  getIt.registerFactoryParam<QuizDocumentSourceController, String?, void>(
    (targetDeckId, _) =>
        QuizDocumentSourceController(targetDeckId: targetDeckId),
  );
  getIt.registerFactoryParam<QuizNotesSourceController, String?, void>(
    (targetDeckId, _) => QuizNotesSourceController(targetDeckId: targetDeckId),
  );
  getIt.registerFactoryParam<QuizJsonImportController, String?, void>(
    (targetDeckId, _) => QuizJsonImportController(targetDeckId: targetDeckId),
  );
  getIt.registerFactoryParam<QuizExistingQuestionsController, String?, void>(
    (targetDeckId, _) =>
        QuizExistingQuestionsController(targetDeckId: targetDeckId),
  );

  getIt.registerLazySingleton<ContentArchiveExportService>(
    () => ContentArchiveExportService(),
  );

  getIt.registerLazySingleton<QuizSourceInspector>(
    () => QuizSourceInspector(
      documentReadRepository: getIt<IScannedDocumentReadRepository>(),
      transcriptionReadRepository: getIt<ITranscriptionReadRepository>(),
    ),
  );

  getIt.registerLazySingleton<IQuizJobQueue>(
    () => QuizJobQueue(
      jobWriteRepository: getIt<IJobWriteRepository>(),
      commander: getIt<ForegroundTaskCommander>(),
    ),
  );

  getIt.registerFactoryParam<FlashcardSessionController, String, void>((
    deckId,
    _,
  ) {
    return FlashcardSessionController(
      deckId: deckId,
      deckRepository: getIt<DeckRepository>(),
      questionRepository: getIt<QuestionRepository>(),
      attemptRepository: getIt<QuizAttemptRepository>(),
      srsRepository: getIt<QuestionSrsRepository>(),
    );
  });

  getIt.registerFactoryParam<QuizSessionController, String, void>((deckId, _) {
    return QuizSessionController(
      deckId: deckId,
      deckRepository: getIt<DeckRepository>(),
      questionRepository: getIt<QuestionRepository>(),
      categoryRepository: getIt<QuizCategoryRepository>(),
      attemptRepository: getIt<QuizAttemptRepository>(),
    );
  });
  getIt.registerFactory<QuizStatsController>(
    () => QuizStatsController(
      activityRepository: getIt<QuizActivityRepository>(),
      deckRepository: getIt<DeckRepository>(),
    ),
  );
  getIt.registerFactoryParam<DeckStatsController, String, void>(
    (deckId, _) => DeckStatsController(
      deckId: deckId,
      activityRepository: getIt<QuizActivityRepository>(),
      deckRepository: getIt<DeckRepository>(),
    ),
  );
  getIt.registerFactoryParam<AttemptStatsController, String, void>(
    (attemptId, _) => AttemptStatsController(
      attemptId: attemptId,
      activityRepository: getIt<QuizActivityRepository>(),
    ),
  );
  getIt.registerFactoryParam<QuizQuickScanController, String?, void>(
    (targetDeckId, _) => QuizQuickScanController(
      targetDeckId: targetDeckId,
      scannerService: getIt<IDocumentScannerService>(),
    ),
  );
  await getIt.allReady();
}
