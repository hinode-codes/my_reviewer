import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/transcription_cancel_button.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/countdown_builder.dart';

class TranscriptionQueuedView extends StatelessWidget {
  const TranscriptionQueuedView({
    super.key,
    required this.state,
    required this.docId,
  });

  final PageTranscriptionQueued state;
  final String docId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = t.docs.transcription.status;

    return Center(
      child: Padding(
        padding: TranscriptionUiConstants.viewPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              state.queueNumber == 1
                  ? status.queued
                  : status.queuedAtPosition(position: state.queueNumber),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              status.queuedDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            TranscriptionCancelButton(docId: docId),
          ],
        ),
      ),
    );
  }
}

class TranscriptionResumedView extends StatelessWidget {
  const TranscriptionResumedView({
    super.key,
    required this.state,
    required this.docId,
  });

  final PageTranscriptionResumed state;
  final String docId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: TranscriptionUiConstants.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator.adaptive(strokeWidth: 2),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  t.docs.transcription.status.partialPreview,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TranscriptionCancelButton(docId: docId),
          if (state.partialOutput.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            MarkdownBody(
              data: state.partialOutput,
              extensionSet: md.ExtensionSet.gitHubWeb,
              // Keep false: callers wrap this in a SelectionArea (or nothing), and
              // selectable here would nest selectables.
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
          ],
        ],
      ),
    );
  }
}

class TranscriptionRetryingView extends StatelessWidget {
  const TranscriptionRetryingView({
    super.key,
    required this.state,
    required this.docId,
  });

  final PageTranscriptionRetrying state;
  final String docId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = t.docs.transcription.status;

    return CountdownBuilder(
      duration: Duration(milliseconds: state.retryDelay),
      // Same restart rule as before: a new job or a new attempt restarts the
      // countdown; a change to retryDelay alone does not.
      restartKey: (state.jobId, state.attempts),
      builder: (context, remaining) {
        final secondsLeft = (remaining.inMilliseconds / 1000).ceil();

        return Center(
          child: Padding(
            padding: TranscriptionUiConstants.viewPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.refresh_rounded,
                  size: TranscriptionUiConstants.statusIconSize,
                  color: scheme.tertiary,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  secondsLeft > 0
                      ? '${status.retrying} (${secondsLeft}s)'
                      : status.retrying,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  status.retryAttemptBody(
                    attempt: state.attempts + 1,
                    max: state.maxAttempts,
                  ),
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (state.errorMessage.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    state.errorMessage,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                TranscriptionCancelButton(docId: docId),
              ],
            ),
          ),
        );
      },
    );
  }
}
