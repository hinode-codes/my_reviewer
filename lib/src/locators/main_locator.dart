import 'dart:async';
import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:my_reviewer/main.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/docs_main_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_edit_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_transcription.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/scan_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_group_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/services/i_document_scanner_service.dart';
import 'package:my_reviewer/src/features/scanned_documents/services/ml_kit_document_scanner_service.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_documents_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_group_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_groups_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/save_and_transcribe_documents_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/update_scanned_group_use_case.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/locators/shared_locators.dart';
import 'package:my_reviewer/src/shared/models/storage/storage_root.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/shared/services/sound/i_sound_service.dart';
import 'package:my_reviewer/src/shared/services/sound/so_loud_sound_service.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  setupCoreLocators(getIt);

  // --- Foreground Tasks & Repositories ---
  getIt.registerSingletonAsync<ForegroundTaskCommander>(() async {
    final commander = ForegroundTaskCommander();

    await commander.initSetup();
    commander.init();

    final storageService = getIt<IFileStorageService>();
    final modelPath = storageService.resolveAbsolutePath(
      baseModelRelativePath,
      root: StorageRoot.support,
    );
    final adapterPath = storageService.resolveAbsolutePath(
      adapterModelRelativePath,
      root: StorageRoot.support,
    );
    final mmprojFilePath = storageService.resolveAbsolutePath(
      mmprojRelativePath,
      root: StorageRoot.support,
    );

    if (await File(modelPath).exists() &&
        await File(adapterPath).exists() &&
        await File(mmprojFilePath).exists()) {
      await commander.start(ForegroundTaskType.ocr);
    }

    return commander;
  });

  getIt.registerLazySingletonAsync<AppSettingsService>(() async {
    final settings = AppSettingsService();

    await settings.initialize();

    return settings;
  });

  getIt.registerLazySingleton<ISoundService>(() {
    final service = SoLoudSoundService();

    unawaited(service.initialize());

    return service;
  }, dispose: (service) => service.dispose());

  // --- Synchronous Lazy Singletons ---
  getIt.registerLazySingleton<IDocumentScannerService>(
    () => MlKitDocumentScannerService(),
  );

  // --- Use Cases ---
  getIt.registerLazySingleton<DeleteScannedGroupUseCase>(() {
    return DeleteScannedGroupUseCase(
      writeRepo: getIt<IScannedDocumentWriteRepository>(),
      transcriptionWriteRepo: getIt<ITranscriptionWriteRepository>(),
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
      transcriptionWriteRepo: getIt<ITranscriptionWriteRepository>(),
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

  getIt.registerFactoryParam<
    GroupEditController,
    String,
    ScannedDocumentGroupModel?
  >((groupId, initialGroup) {
    return GroupEditController(groupId: groupId, initialGroup: initialGroup);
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
      initialDocuments: args.initialDocuments,
    );
  });

  getIt.registerFactoryParam<PageTranscriptionController, String, void>((
    groupId,
    _,
  ) {
    return PageTranscriptionController(
      groupId: groupId,
      transcriptionReadRepository: getIt<ITranscriptionReadRepository>(),
      jobReadRepository: getIt<IJobReadRepository>(),
      jobWriteRepository: getIt<IJobWriteRepository>(),
      storageService: getIt<IFileStorageService>(),
    );
  });
  getIt.registerFactory<SettingsController>(() => SettingsController());

  // kinda confusing because we intend to 'lazily' load everything,
  // but now we're awaiting on the 'storage' that's supposedly the reason
  // why other classes like repositories are async. But, for the sake of
  // not changing stuff yet, this stays here.
  // As a reminder, in the future, fool-proof a proper design for communication of getIt,
  // business logic, and the UI to make full use of lazy loading classes.
  await getIt.allReady();
}
