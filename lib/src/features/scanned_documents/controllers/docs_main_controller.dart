import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_group_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_groups_use_case.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/controllers/selection/selectable_items.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';

class DocsMainController extends ChangeNotifier {
  static const _groupsPageSize = 10;

  DocsMainController()
    : readRepository = getIt(),
      groups = SelectableItems(
        itemsFor: (limit) => getIt<IScannedDocumentReadRepository>()
            .watchScannedDocumentGroups(limit: limit)
            .distinct((previous, current) => listEquals(previous, current)),
        pageSize: _groupsPageSize,
        keyOf: (group) => group.id,
      ) {
    deleteTask = TaskController<void>(_deleteSelected);
    groups.addListener(notifyListeners);
  }

  final IScannedDocumentReadRepository readRepository;
  final SelectableItems<ScannedDocumentGroupModel> groups;
  late final TaskController<void> deleteTask;

  Future<void> _deleteSelected(
    MyReviewerTaskProgressCallback onProgress,
  ) async {
    final deleteGroupsUseCase = getIt<DeleteScannedGroupsUseCase>();

    await deleteGroupsUseCase([
      for (final group in groups.selectedItems) group.id,
    ], onProgress: onProgress);

    groups.exitSelectionMode();
  }

  @override
  void dispose() {
    groups
      ..removeListener(notifyListeners)
      ..dispose();
    deleteTask.dispose();
    super.dispose();
  }
}
