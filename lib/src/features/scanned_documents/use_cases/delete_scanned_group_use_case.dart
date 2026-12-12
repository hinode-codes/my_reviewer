// delete_scanned_group_use_case.dart
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/models/use_case.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';

class DeleteScannedGroupUseCase implements UseCase<String, void> {
  const DeleteScannedGroupUseCase({
    required this._writeRepo,
    required this._jobWriteRepository,
  });

  final IScannedDocumentWriteRepository _writeRepo;
  final IJobWriteRepository _jobWriteRepository;

  @override
  Future<void> call(
    String groupId, {
    MyReviewerTaskProgressCallback? onProgress,
  }) async {
    onProgress?.call(const TaskProgress.preparing());

    final counter = TaskProgressCounter(total: 3, onProgress: onProgress);

    counter.next();
    await _jobWriteRepository.cancelByGroupId(groupId);

    counter.next();
    await _writeRepo.deleteScannedDocumentGroup(groupId);

    counter.next();
    await _jobWriteRepository.deleteByGroupId(groupId);

    onProgress?.call(const TaskProgress.finishing());
  }
}
