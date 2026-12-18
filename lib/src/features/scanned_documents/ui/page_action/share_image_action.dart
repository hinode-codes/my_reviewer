import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/page_action_button.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/export/export_payload.dart';
import 'package:my_reviewer/src/shared/ui/export/present_export.dart';
import 'package:my_reviewer/src/shared/utils/file_name_utils.dart';
import 'package:provider/provider.dart';

/// Opens the export sheet (save to gallery / share) for the image on screen.
class ShareImageAction extends StatelessWidget {
  const ShareImageAction({super.key});

  @override
  Widget build(BuildContext context) {
    final docId = context.select<PageViewerController, String?>(
      (c) => c.docAt(c.currentIndex)?.id,
    );

    return PageActionButton(
      icon: Icons.share_outlined,
      label: t.docs.transcription.actions.export,
      onPressed: docId == null ? null : () => _showExportSheet(context),
    );
  }

  Future<void> _showExportSheet(BuildContext context) async {
    final viewer = context.read<PageViewerController>();
    final doc = viewer.docAt(viewer.currentIndex);

    if (doc == null) {
      return;
    }

    final ext = doc.ext.startsWith('.') ? doc.ext : '.${doc.ext}';
    final fileName = safeFileName(doc.name, extension: ext);

    return presentExport(
      context,
      title: doc.name.isEmpty ? fileName : doc.name,
      payload: ImageExportPayload.fromPath(
        filePath: viewer.absolutePathFor(doc),
        fileName: fileName,
        ext: doc.ext,
      ),
    );
  }
}
