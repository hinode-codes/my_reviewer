import 'dart:io';

import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/models/storage/storage_root.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

Future<bool> areAllModelsDownloaded(IFileStorageService storageService) async {
  const paths = [
    baseModelRelativePath,
    adapterModelRelativePath,
    mmprojRelativePath,
  ];

  for (final relPath in paths) {
    final absPath = storageService.resolveAbsolutePath(
      relPath,
      root: StorageRoot.support,
    );
    final file = File(absPath);
    if (!await file.exists() || await file.length() == 0) {
      return false;
    }
  }
  return true;
}
