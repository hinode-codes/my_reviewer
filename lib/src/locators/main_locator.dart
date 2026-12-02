import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/docs_main_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_edit_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_transcription.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/scan_controller.dart';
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
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/shared/services/sound/i_sound_service.dart';
import 'package:my_reviewer/src/shared/services/sound/so_loud_sound_service.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  setupCoreLocators(getIt);

  final commander = ForegroundTaskCommander();
  final settings = AppSettingsService();
  final soLoudService = SoLoudSoundService();

  unawaited(settings.initialize());
  unawaited(soLoudService.initialize());

  getIt.registerSingleton<ForegroundTaskCommander>(commander);
  getIt.registerSingleton<AppSettingsService>(settings);
  getIt.registerSingleton<ISoundService>(
    soLoudService,
    dispose: (service) => service.dispose(),
  );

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

  await getIt.allReady();
}
