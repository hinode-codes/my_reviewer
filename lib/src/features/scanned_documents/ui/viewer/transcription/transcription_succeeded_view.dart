import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/image_aspect_ratio_cache.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_correction_sheet.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_builder.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_view.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:my_reviewer/src/shared/ui/fit_width_scroll_view.dart';
import 'package:provider/provider.dart';

class TranscriptionSucceededView extends StatefulWidget {
  const TranscriptionSucceededView({
    super.key,
    required this.docId,
    required this.state,
  });

  final String docId;
  final PageTranscriptionSucceeded state;

  @override
  State<TranscriptionSucceededView> createState() =>
      _TranscriptionSucceededViewState();
}

class _TranscriptionSucceededViewState
    extends State<TranscriptionSucceededView> {
  double _aspectRatio = ImageAspectRatioCache.fallbackAspectRatio;
  String? _resolvedPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAspectRatio();
  }

  @override
  void didUpdateWidget(TranscriptionSucceededView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.docId != widget.docId) {
      _syncAspectRatio();
    }
  }

  void _syncAspectRatio() {
    final viewer = context.read<PageViewerController>();
    final doc = _findDoc(viewer, widget.docId);
    if (doc == null) return;

    final path = viewer.absolutePathFor(doc);
    if (path == _resolvedPath) return;
    _resolvedPath = path;

    final cached = ImageAspectRatioCache.peek(path);
    if (cached != null) {
      _aspectRatio = cached;
      return;
    }

    ImageAspectRatioCache.resolve(path).then((ratio) {
      if (!mounted || _resolvedPath != path) return;
      if ((ratio - _aspectRatio).abs() > 0.001) {
        setState(() => _aspectRatio = ratio);
      }
    });
  }

  static ScannedDocumentModel? _findDoc(
    PageViewerController viewer,
    String docId,
  ) {
    for (final doc in viewer.loaded.values) {
      if (doc.id == docId) return doc;
    }
    final current = viewer.docAt(viewer.currentIndex);
    return current?.id == docId ? current : null;
  }

  Future<void> transcribeAgain(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: t.docs.transcription.dialogs.transcribeAgain.title,
      message: t.docs.transcription.dialogs.transcribeAgain.message,
      confirmLabel:
          t.docs.transcription.dialogs.transcribeAgain.actions.confirm,
      cancelLabel: t.docs.transcription.dialogs.transcribeAgain.actions.cancel,
    );

    if (!context.mounted) {
      return;
    }

    if (confirmed == ConfirmChoice.confirm) {
      context.read<PageViewerTranscriptionController>().requeue(
        widget.state.jobId,
        resetProgress: true,
      );
    }
  }

  Future<void> _onIllegibleTap(BuildContext context, int lineIndex) async {
    final around = OcrSvgBuilder.contextAroundLine(
      widget.state.content,
      lineIndex,
    );

    if (around == null) {
      return;
    }

    final controller = context.read<PageViewerTranscriptionController>();
    final replacement = await IllegibleCorrectionSheet.show(
      context,
      before: around.before,
      after: around.after,
    );

    if (replacement == null) {
      return;
    }

    await controller.replaceIllegible(
      jobId: widget.state.jobId,
      lineIndex: lineIndex,
      replacement: replacement,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (widget.state.content.trim().isEmpty) {
      return Center(
        child: Text(
          t.docs.transcription.empty.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final parsedItems = OcrSvgBuilder.parseItems(widget.state.content);
    final isFullScreen = context.select<FullScreenController, bool>(
      (b) => b.isFullScreen,
    );

    return Padding(
      padding: TranscriptionUiConstants.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: FitWidthScrollView(
              aspectRatio: _aspectRatio,
              minFillFraction: TranscriptionUiConstants.minFitWidthFraction,
              // Per page: the viewer's bucket keeps each page's offset when you
              // flip to the image and back.
              scrollKey: PageStorageKey<String>(
                '${TranscriptionUiConstants.scrollStorageKeyPrefix}${widget.docId}',
              ),
              child: OcrSvgView(
                jsonl: widget.state.content,
                parsedItems: parsedItems,
                aspectRatio: _aspectRatio,
                onIllegibleTap: (lineIndex) =>
                    _onIllegibleTap(context, lineIndex),
              ),
            ),
          ),
          if (!isFullScreen) ...[
            const SizedBox(height: AppSpacing.md),
            SelectionContainer.disabled(
              child: ElevatedButton.icon(
                onPressed: () {
                  unawaited(transcribeAgain(context));
                },
                icon: const Icon(Icons.refresh_outlined),
                label: Text(t.docs.transcription.actions.transcribeAgain),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
