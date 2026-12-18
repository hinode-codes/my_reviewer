import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/export/export_action.dart';
import 'package:my_reviewer/src/shared/models/export/export_payload.dart';
import 'package:my_reviewer/src/shared/models/export/export_result.dart';

/// Shows the snackbar for [result], or nothing when there is nothing to say.
///
/// Only completed saves confirm, cancelled dialogs stay silent, and save/share
/// report failures.
void showExportResult(
  BuildContext context, {
  required ExportAction action,
  required ExportPayload payload,
  required ExportResult result,
}) {
  final message = switch (result) {
    ExportCompleted() => switch (action) {
      ExportAction.download => t.common.export.saved(
        fileName: payload.fileName,
      ),
      ExportAction.saveToGallery => t.common.export.savedToGallery(
        fileName: payload.fileName,
      ),
      ExportAction.copy || ExportAction.share => null,
    },
    ExportCancelled() => null,
    ExportFailed(:final error) => switch (action) {
      ExportAction.download ||
      ExportAction.saveToGallery => t.common.export.failedToSave(error: error),
      ExportAction.share => t.common.export.failedToShare(error: error),
      ExportAction.copy => null,
    },
  };

  if (message == null) {
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
