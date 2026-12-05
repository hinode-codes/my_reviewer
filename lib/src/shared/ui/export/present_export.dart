import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/models/export/export_action.dart';
import 'package:my_reviewer/src/shared/models/export/export_payload.dart';
import 'package:my_reviewer/src/shared/services/export/i_export_service.dart';
import 'package:my_reviewer/src/shared/ui/export/export_result_snack_bar.dart';
import 'package:my_reviewer/src/shared/ui/export/export_sheet.dart';

/// The whole export flow for any screen: pick an action in a sheet, run it on
/// [payload], report the outcome. The caller only supplies what is being
/// exported ([payload]) and what to call it in the sheet ([title]).
Future<void> presentExport(
  BuildContext context, {
  required String title,
  required ExportPayload payload,
}) async {
  final action = await showModalBottomSheet<ExportAction>(
    context: context,
    showDragHandle: true,
    builder: (_) =>
        ExportSheet(title: title, actions: payload.supportedActions),
  );

  if (action == null || !context.mounted) return;

  final result = await getIt<IExportService>().run(
    action,
    payload,
    shareOrigin: _shareOriginOf(context),
  );

  if (!context.mounted) return;

  showExportResult(context, action: action, payload: payload, result: result);
}

Rect? _shareOriginOf(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;

  return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
}
