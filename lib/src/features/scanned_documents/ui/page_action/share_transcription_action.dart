import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/transcription_export_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/image_aspect_ratio_cache.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_builder.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/export/present_export.dart';
import 'package:provider/provider.dart';

import 'current_transcription.dart';
import 'page_action_button.dart';

/// Opens the export sheet for the page on screen. Dimmed until it has a
/// finished transcription.
class ShareTranscriptionAction extends StatelessWidget {
  const ShareTranscriptionAction({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watchCurrentSucceededTranscription();

    return PageActionButton(
      icon: Icons.share_outlined,
      label: t.docs.transcription.actions.export,
      onPressed: state == null ? null : () => _showExportSheet(context, state),
    );
  }

  Future<void> _showExportSheet(
    BuildContext context,
    PageTranscriptionSucceeded state,
  ) async {
    final viewer = context.read<PageViewerController>();
    final doc = viewer.docAt(viewer.currentIndex);
    final palette = OcrSvgPalette.fromTheme(Theme.of(context));

    final aspectRatio = doc == null
        ? ImageAspectRatioCache.fallbackAspectRatio
        : await ImageAspectRatioCache.resolve(viewer.absolutePathFor(doc));

    if (!context.mounted) return;

    return presentExport(
      context,
      title: doc?.name ?? t.docs.transcription.exportFallbackTitle,
      payload: state.toExportPayload(
        docName: doc?.name,
        palette: palette,
        aspectRatio: aspectRatio,
      ),
    );
  }
}
