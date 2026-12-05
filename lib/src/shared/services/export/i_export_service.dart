import 'dart:ui';

import 'package:my_reviewer/src/shared/models/export/export_action.dart';
import 'package:my_reviewer/src/shared/models/export/export_payload.dart';
import 'package:my_reviewer/src/shared/models/export/export_result.dart';

abstract interface class IExportService {
  /// Runs [action] on [payload]. [shareOrigin] anchors the share popover on
  /// platforms that need one (iPad); only [ExportAction.share] reads it.
  Future<ExportResult> run(
    ExportAction action,
    ExportPayload payload, {
    Rect? shareOrigin,
  });
}
