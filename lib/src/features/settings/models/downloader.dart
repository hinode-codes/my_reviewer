import 'dart:io';
import 'dart:math';

import 'package:background_downloader/background_downloader.dart';
import 'package:my_reviewer/src/features/settings/services/downloader.dart'
    show modelGroup;
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/models/storage/storage_root.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

enum ModelBundleStatus { notStarted, inProgress, partialOrPaused, complete }

/// The files that make up the model bundle. One list, so the counter, the
/// progress maths and the screen's initial state can never disagree.
const modelRelativePaths = [
  baseModelRelativePath,
  adapterModelRelativePath,
  mmprojRelativePath,
];

class ModelDownloadState {
  final ModelBundleStatus status;
  final int completedCount;
  final int totalCount;
  final double overallProgress;

  const ModelDownloadState({
    required this.status,
    required this.completedCount,
    required this.totalCount,
    required this.overallProgress,
  });

  ModelDownloadState.notStarted()
    : status = ModelBundleStatus.notStarted,
      completedCount = 0,
      totalCount = modelRelativePaths.length,
      overallProgress = 0.0;

  /// This state with the live progress of the files still downloading
  /// folded in. Finished files count as 1.0 each, so the bar moves on
  /// every progress update without any disk or database read.
  ModelDownloadState withInFlightProgress(Iterable<double> inFlight) {
    final inFlightSum = inFlight.fold<double>(0.0, (sum, p) => sum + p);

    return ModelDownloadState(
      status: ModelBundleStatus.inProgress,
      completedCount: completedCount,
      totalCount: totalCount,
      overallProgress: ((completedCount + inFlightSum) / totalCount).clamp(
        0.0,
        1.0,
      ),
    );
  }
}

Future<ModelDownloadState> getQwenModelStatus() async {
  int filesOnDisk = 0;
  for (final relPath in modelRelativePaths) {
    final absPath = (await getIt.getAsync<IFileStorageService>())
        .resolveAbsolutePath(relPath, root: StorageRoot.support);
    final file = File(absPath);
    if (await file.exists() && await file.length() > 0) {
      filesOnDisk++;
    }
  }

  if (filesOnDisk == modelRelativePaths.length) {
    return ModelDownloadState(
      status: ModelBundleStatus.complete,
      completedCount: filesOnDisk,
      totalCount: modelRelativePaths.length,
      overallProgress: 1.0,
    );
  }

  final records = await FileDownloader().database.allRecords(group: modelGroup);
  if (records.isEmpty && filesOnDisk == 0) {
    return ModelDownloadState.notStarted();
  }

  final isRunning = records.any(
    (r) =>
        r.status == TaskStatus.running ||
        r.status == TaskStatus.enqueued ||
        r.status == TaskStatus.waitingToRetry,
  );

  double progressSum = 0.0;
  int completeRecords = 0;
  for (final r in records) {
    if (r.status == TaskStatus.complete) {
      progressSum += 1.0;
      completeRecords++;
    } else if (r.progress > 0) {
      progressSum += r.progress;
    }
  }

  return ModelDownloadState(
    status: isRunning
        ? ModelBundleStatus.inProgress
        : ModelBundleStatus.partialOrPaused,
    // A completed record counts even if the disk check misses the file.
    completedCount: max(filesOnDisk, completeRecords),
    totalCount: modelRelativePaths.length,
    overallProgress: (progressSum / modelRelativePaths.length).clamp(0.0, 1.0),
  );
}
