import 'dart:async';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

class TranscriptionSucceededView extends StatefulWidget {
  const TranscriptionSucceededView({super.key, required this.state});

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
        controller: _scrollController,
        padding: TranscriptionUiConstants.contentPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MarkdownBody(
              data: widget.state.markdown,
              extensionSet: md.ExtensionSet.gitHubWeb,
              // Keep false when wrapped in SelectionArea to avoid nested selectables
              selectable: false,
              styleSheet: MarkdownStyleSheet(
                p: theme.textTheme.bodyLarge?.copyWith(
                  height: TranscriptionUiConstants.transcriptionLineHeight,
                ),
                blockquoteDecoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  border: Border(
                    left: BorderSide(color: scheme.primary, width: 3),
                  ),
                ),
                codeblockDecoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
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
