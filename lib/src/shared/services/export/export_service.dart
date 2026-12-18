import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:gal/gal.dart';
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
      ExportAction.saveToGallery => _saveToGallery(payload),
      ExportAction.copy => _copy(payload),
      ExportAction.share => _share(payload, shareOrigin),
    };
  }

  Future<Directory> _ensureStagingDir() async {
    final tempDir = await getTemporaryDirectory();
    final exportDir = Directory(p.join(tempDir.path, _shareStagingDirName));

    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    return exportDir;
  }

  Future<ExportResult> _download(ExportPayload payload) async {
    try {
      final data = switch (payload) {
        ImageExportPayload(:final filePath) => await File(
          filePath,
        ).readAsBytes(),
        TextExportPayload() || SvgExportPayload() => payload.bytes,
      };

      final savedPath = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          data: data,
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

  Future<ExportResult> _saveToGallery(ExportPayload payload) async {
    if (payload is! ImageExportPayload) {
      return ExportFailed(
        UnsupportedError('Only images can be saved to the gallery.'),
      );
    }

    try {
      if (!await Gal.hasPermission()) {
        final granted = await Gal.requestPermission();
        if (!granted) {
          return const ExportCancelled();
        }
      }

      // Stage under payload.fileName so the gallery entry uses the document's
      // readable name instead of the UUID filename stored on disk.
      final exportDir = await _ensureStagingDir();
      final tempSubDir = await exportDir.createTemp('gallery_');
      final stagedFile = File(p.join(tempSubDir.path, payload.fileName));

      try {
        await File(payload.filePath).copy(stagedFile.path);
        await Gal.putImage(stagedFile.path);
        return const ExportCompleted();
      } finally {
        try {
          await tempSubDir.delete(recursive: true);
        } catch (_) {}
      }
    } on GalException catch (e) {
      if (e.type == GalExceptionType.permissionDenied) {
        return const ExportCancelled();
      }
      return ExportFailed(e);
    } catch (e) {
      return ExportFailed(e);
    }
  }

  Future<ExportResult> _copy(ExportPayload payload) async {
    final text = switch (payload) {
      TextExportPayload(:final text) => text,
      SvgExportPayload(:final plainText) => plainText,
      ImageExportPayload() => null,
    };

    if (text == null) {
      return ExportFailed(UnsupportedError('Images cannot be copied as text.'));
    }

    await Clipboard.setData(ClipboardData(text: text));
    return const ExportCompleted();
  }

  Future<ExportResult> _share(ExportPayload payload, Rect? shareOrigin) async {
    try {
      final exportDir = await _ensureStagingDir();
      final tempFile = File(p.join(exportDir.path, payload.fileName));

      switch (payload) {
        case ImageExportPayload(:final filePath):
          await File(filePath).copy(tempFile.path);
        case TextExportPayload() || SvgExportPayload():
          await tempFile.writeAsBytes(payload.bytes, flush: true);
      }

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
