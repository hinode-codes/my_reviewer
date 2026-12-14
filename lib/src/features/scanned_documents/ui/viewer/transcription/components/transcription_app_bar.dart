import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/move_page_button.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/transcription_export_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/image_aspect_ratio_cache.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_builder.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/export/present_export.dart';
import 'package:provider/provider.dart';

class TranscriptionAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const TranscriptionAppBar({super.key});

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

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final currentDocId = context.select<PageViewerController, String?>(
      (c) => c.docAt(c.currentIndex)?.id,
    );

    final succeededState = context
        .select<PageViewerTranscriptionController, PageTranscriptionSucceeded?>(
          (c) {
            if (currentDocId == null) {
              return null;
            }

            final state = c.stateFor(currentDocId);
            return state is PageTranscriptionSucceeded ? state : null;
          },
        );

    final isSucceeded = succeededState != null;

    final (title, counter) = context
        .select<PageViewerController, (String, String)>((c) {
          final index = c.currentIndex;
          final doc = c.docAt(index);
          return (doc?.name ?? '', '${index + 1} / ${c.totalCount}');
        });

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            counter,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        if (isSucceeded) ...[
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: t.docs.transcription.actions.export,
            onPressed: () {
              _showExportSheet(context, succeededState);
            },
          ),
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: t.docs.transcription.actions.readingMode,
            onPressed: () {
              context.read<FullScreenController>().enter();
            },
          ),
        ],
        const MovePageButton(),
      ],
    );
  }
}
