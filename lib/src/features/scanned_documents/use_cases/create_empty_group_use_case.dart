import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/models/use_case.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';

typedef CreateEmptyGroupParams = ({String groupName, String? folderId});

/// Creates a document group with no pages yet and returns its generated id.
class CreateEmptyGroupUseCase
    implements UseCase<CreateEmptyGroupParams, String> {
  const CreateEmptyGroupUseCase({required this._writeRepo});

  final IScannedDocumentWriteRepository _writeRepo;

  @override
  Future<String> call(
    CreateEmptyGroupParams params, {
    MyReviewerTaskProgressCallback? onProgress,
  }) async {
    final trimmedName = params.groupName.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(
        params.groupName,
        'groupName',
        'Group name cannot be empty.',
      );
    }

    onProgress?.call(const TaskProgress.preparing());

    final groupId = generateId();
    await _writeRepo.createEmptyScannedDocumentGroup(
      groupId: groupId,
      groupName: trimmedName,
      folderId: params.folderId,
    );

    onProgress?.call(const TaskProgress.finishing());
    return groupId;
  }
}
