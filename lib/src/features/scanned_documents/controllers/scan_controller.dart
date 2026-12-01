import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/scan_preview_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/scan_session_snapshot.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/scanner.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/save_and_transcribe_documents_use_case.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';

class ScanController extends ChangeNotifier {
  ScanController() : previewController = ScanPreviewController() {
    logger.info("Initialized ScanController");

    previewController.addListener(_onPreviewChanged);

    saveTask = TaskController<void>(_save);
  }

  final ScanPreviewController previewController;
  late final TaskController<void> saveTask;

  ScanSessionPhase _session = ScanSessionPhase.editing;
  ScanSessionPhase get session => _session;

  bool _disposed = false;

  // NewScanController: nothing is stored yet, so any page is unsaved work.
  SaveAvailability get saveAvailability => switch (_session) {
    ScanSessionPhase.saved => SaveAvailability.nothingToSave,
    ScanSessionPhase.editing =>
      previewController.pageCount == 0
          ? SaveAvailability.nothingToSave
          : SaveAvailability.available,
  };

  ScanExitGuard get exitGuard => switch (_session) {
    ScanSessionPhase.saved => ScanExitGuard.allowed,
    ScanSessionPhase.editing =>
      previewController.pageCount == 0
          ? ScanExitGuard.allowed
          : ScanExitGuard.confirmNeeded,
  };

  void _onPreviewChanged() {
    // If the user scans/edits again after a save, mark the session dirty again.
    if (_session == ScanSessionPhase.saved &&
        previewController.pendingPages.isNotEmpty) {
      _session = ScanSessionPhase.editing;
    }

    notifyListeners();
  }

  Future<void> _save(MyReviewerTaskProgressCallback onProgress) async {
    final saveScannedGroupUseCase = getIt<SaveScannedGroupUseCase>();

    final snapshot = previewController.snapshot;
    final pendingPages = previewController.pendingPages;

    if (pendingPages.isEmpty) {
      return;
    }

    await saveScannedGroupUseCase((
      groupId: snapshot.groupId,
      groupName: snapshot.groupName,
      pages: pendingPages,
    ), onProgress: onProgress);

    if (_disposed) {
      return;
    }

    _session = ScanSessionPhase.saved;
    previewController.committed(ScanSessionSnapshot.empty);
  }

  @override
  void dispose() {
    logger.info("Called dispose() in ScanController");

    _disposed = true;

    previewController
      ..removeListener(_onPreviewChanged)
      ..dispose();
    saveTask.dispose();
    super.dispose();
  }
}
