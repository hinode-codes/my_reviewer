import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/scan_preview_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/scan_session_snapshot.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/scanner.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_groups_use_case.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/update_scanned_group_use_case.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';

class GroupEditController extends ChangeNotifier {
  GroupEditController({required this._groupId})
    : _readRepository = getIt(),
      previewController = ScanPreviewController(),
      _status = ItemsStatus.loading,
      _baseline = ScanSessionSnapshot.empty {
    logger.info("Initialized GroupEditController");

    previewController.addListener(_onPreviewChanged);

    saveTask = TaskController<void>(_save);
  }

  final IScannedDocumentReadRepository _readRepository;

  final String _groupId;

  final ScanPreviewController previewController;
  late final TaskController<void> saveTask;

  ScanSessionSnapshot _baseline;

  ScanSessionPhase _session = ScanSessionPhase.editing;
  ScanSessionPhase get session => _session;

  ItemsStatus _status;
  ItemsStatus get status => _status;

  bool _disposed = false;

  bool get _matchesBaseline => previewController.snapshot == _baseline;

  // EditScanController: unsaved means the draft differs from what was loaded.
  // That includes an emptied group, whose save deletes it.
  SaveAvailability get saveAvailability => switch (_session) {
    ScanSessionPhase.saved => SaveAvailability.nothingToSave,
    ScanSessionPhase.editing =>
      _matchesBaseline
          ? SaveAvailability.nothingToSave
          : SaveAvailability.available,
  };

  ScanExitGuard get exitGuard => switch (_session) {
    ScanSessionPhase.saved => ScanExitGuard.allowed,
    ScanSessionPhase.editing =>
      _matchesBaseline ? ScanExitGuard.allowed : ScanExitGuard.confirmNeeded,
  };

  Future<void> initialize() async {
    logger.info("Called initialize() in GroupEditController");

    try {
      // Always the full set, never a seed: a draft missing pages would make
      // every absent page look deleted, and Save would remove them.
      final (group, documents) = await (
        _readRepository.getScannedDocumentGroup(_groupId),
        // Assumed name: use whatever PageViewerController calls to fetch
        // all of a group's documents.
        _readRepository.getScannedDocumentsByGroupId(_groupId),
      ).wait;

      if (_disposed) {
        return;
      }

      _baseline = ScanSessionSnapshot.stored(
        group: group,
        documents: documents,
      );
      _status = ItemsStatus.ready;

      previewController.reset(_baseline);
    } catch (err) {
      // ...existing catch block unchanged...
    }

    notifyListeners();
  }

  void _onPreviewChanged() {
    if (_session == ScanSessionPhase.saved && !_matchesBaseline) {
      _session = ScanSessionPhase.editing;
    }

    notifyListeners();
  }

  Future<void> _save(MyReviewerTaskProgressCallback onProgress) async {
    logger.info("Called _save() in GroupEditController");

    final snapshot = previewController.snapshot;

    if (snapshot.pages.isEmpty) {
      // Only delete if the group had pages before editing; otherwise keep an
      // already-empty created group (renaming it if its name changed).
      if (_baseline.pages.isNotEmpty) {
        final deleteGroupsUseCase = getIt<DeleteScannedGroupsUseCase>();

        await deleteGroupsUseCase([snapshot.groupId], onProgress: onProgress);
      } else if (snapshot.groupName != _baseline.groupName) {
        await getIt<IScannedDocumentWriteRepository>()
            .updateScannedDocumentGroupName(
              groupId: snapshot.groupId,
              newGroupName: snapshot.groupName,
            );
      }

      if (_disposed) {
        return;
      }

      _markSaved(snapshot);
      return;
    }

    final updateGroupUseCase = getIt<UpdateScannedGroupUseCase>();

    await updateGroupUseCase((
      groupId: snapshot.groupId,
      groupName: snapshot.groupName,
      existingDocuments: snapshot.storedDocuments,
      newPages: snapshot.pendingPages,
    ), onProgress: onProgress);

    if (_disposed) {
      return;
    }

    _markSaved(snapshot);
  }

  /// Set before `committed`, so its single notify already carries the
  /// finished state; nothing can observe "saved but still dirty".
  void _markSaved(ScanSessionSnapshot snapshot) {
    _session = ScanSessionPhase.saved;
    previewController.committed(snapshot);
  }

  @override
  void dispose() {
    logger.info("Called dispose() in GroupEditController");

    _disposed = true;
    previewController
      ..removeListener(_onPreviewChanged)
      ..dispose();
    saveTask.dispose();
    super.dispose();
  }
}
