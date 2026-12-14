import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:my_reviewer/src/shared/models/export/export_action.dart';
import 'package:my_reviewer/src/shared/models/export/export_payload.dart';
import 'package:my_reviewer/src/shared/models/export/export_result.dart';
import 'package:my_reviewer/src/shared/services/export/i_export_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Folder under the temp directory where files are staged before sharing.
const _shareStagingDirName = 'exports';

class ExportService implements IExportService {
  const ExportService();

  @override
  Future<ExportResult> run(
    ExportAction action,
    ExportPayload payload, {
    Rect? shareOrigin,
  }) {
    return switch (action) {
      ExportAction.download => _download(payload),
      ExportAction.copy => _copy(payload),
      ExportAction.share => _share(payload, shareOrigin),
    };
  }

  Future<ExportResult> _download(ExportPayload payload) async {
    try {
      final savedPath = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: payload.bytes,
          fileName: payload.fileName,
          mimeTypesFilter: payload.mimeTypesFilter,
        ),
      );

      return savedPath == null
          ? const ExportCancelled()
          : const ExportCompleted();
    } catch (e) {
      return ExportFailed(e);
    }
  }

  Future<ExportResult> _copy(ExportPayload payload) async {
    final text = switch (payload) {
      TextExportPayload(:final text) => text,
      SvgExportPayload(:final plainText) => plainText,
    };

    await Clipboard.setData(ClipboardData(text: text));
    return const ExportCompleted();
  }

  Future<ExportResult> _share(ExportPayload payload, Rect? shareOrigin) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final exportDir = Directory(p.join(tempDir.path, _shareStagingDirName));

      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      final tempFile = File(p.join(exportDir.path, payload.fileName));
      await tempFile.writeAsBytes(payload.bytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              tempFile.path,
              name: payload.fileName,
              mimeType: payload.mimeType,
            ),
          ],
          fileNameOverrides: [payload.fileName],
          subject: payload.fileName,
          sharePositionOrigin: shareOrigin,
        ),
      );

      return const ExportCompleted();
    } catch (e) {
      return ExportFailed(e);
    }
  }
}
