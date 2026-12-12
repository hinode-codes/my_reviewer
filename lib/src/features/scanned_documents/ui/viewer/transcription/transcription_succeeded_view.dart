import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_correction_sheet.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_markdown_extension.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_text.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/transcription_markdown_body.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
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
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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

  // State tear-off on purpose: MarkdownBody only re-parses when data or
  // style changes, so the callback handed to its builders stays valid.
  Future<void> _onIllegibleTap(BuildContext _, int index) async {
    final around = IllegibleText.contextAround(widget.state.markdown, index);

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
      index: index,
      replacement: replacement,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (widget.state.markdown.trim().isEmpty) {
      return Center(
        child: Text(
          t.docs.transcription.empty.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return SelectionArea(
      child: SingleChildScrollView(
        key: PageStorageKey('transcription_succeeded_${widget.docId}'),
        controller: _scrollController,
        padding: TranscriptionUiConstants.contentPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TranscriptionMarkdownBody(
              data: widget.state.markdown,
              extraExtensions: [
                IllegibleMarkdownExtension(onTap: _onIllegibleTap),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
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
        ),
      ),
    );
  }
}
