import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/image_aspect_ratio_cache.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

import 'page_details_formatting.dart';

/// Gallery-style metadata card showing name, dimensions • file size, and
/// transcription stats or current OCR job status.
class PageDetailsCard extends StatelessWidget {
  const PageDetailsCard({
    super.key,
    required this.docName,
    required this.dimensions,
    required this.fileSizeBytes,
    required this.transcriptionRow,
    required this.transcriptionState,
  });

  final String docName;
  final ImageDimensions? dimensions;
  final int? fileSizeBytes;
  final ScannedDocumentTranscriptionModel? transcriptionRow;
  final PageTranscriptionState transcriptionState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dividerColor = scheme.outlineVariant.withValues(alpha: 0.35);

    final sizeMeta = _buildImageMeta();
    final hasTranscription =
        transcriptionRow != null ||
        transcriptionState is PageTranscriptionSucceeded;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: scheme.surfaceContainerHigh,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              docName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: dividerColor),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + AppSpacing.xs,
            ),
            child: Text(
              sizeMeta,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: dividerColor),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: hasTranscription
                ? _TranscriptionSection(
                    transcriptionRow: transcriptionRow,
                    transcriptionState: transcriptionState,
                  )
                : _JobStatusLine(state: transcriptionState),
          ),
        ],
      ),
    );
  }

  String _buildImageMeta() {
    final parts = <String>[
      if (dimensions != null) '${dimensions!.width}×${dimensions!.height}',
      if (fileSizeBytes != null) formatDetailsFileSize(fileSizeBytes!),
    ];

    return parts.isEmpty ? '—' : parts.join(' • ');
  }
}

class _TranscriptionSection extends StatelessWidget {
  const _TranscriptionSection({
    required this.transcriptionRow,
    required this.transcriptionState,
  });

  final ScannedDocumentTranscriptionModel? transcriptionRow;
  final PageTranscriptionState transcriptionState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = transcriptionState;
    final row = transcriptionRow;

    final int wordCount;
    final int readTimeMs;
    final int transcribeTimeMs;

    if (row != null) {
      wordCount = row.wordCount;
      readTimeMs = row.timeMsToRead;
      transcribeTimeMs = row.timeMsToTranscribe;
    } else if (state is PageTranscriptionSucceeded) {
      wordCount = state.wordCount;
      readTimeMs = state.readingTimeMs;
      transcribeTimeMs = state.timeMsToTranscribe;
    } else {
      return _JobStatusLine(state: state);
    }

    final showJobStatus =
        state is! PageTranscriptionSucceeded &&
        state is! PageTranscriptionNone &&
        state is! PageTranscriptionLoading;

    final detailStyle = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          t.docs.transcription.actions.view,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          t.docs.viewer.details.readTime(
            duration: formatDetailsDuration(readTimeMs),
          ),
          style: detailStyle,
        ),
        Text(
          t.docs.transcription.stats.wordCount(n: wordCount),
          style: detailStyle,
        ),
        Text(
          t.docs.viewer.details.transcribeTime(
            duration: formatDetailsDuration(transcribeTimeMs),
          ),
          style: detailStyle,
        ),
        if (showJobStatus) ...[
          const SizedBox(height: AppSpacing.sm),
          _JobStatusLine(state: state),
        ],
      ],
    );
  }
}

class _JobStatusLine extends StatelessWidget {
  const _JobStatusLine({required this.state});

  final PageTranscriptionState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = switch (state) {
      PageTranscriptionLoading() => t.common.status.loading,
      PageTranscriptionLoadFailed() =>
        t.docs.transcription.errors.failedToLoadView,
      PageTranscriptionNone() => t.docs.viewer.details.noTranscription,
      PageTranscriptionQueued(:final queueNumber) =>
        t.docs.transcription.status.queuedAtPosition(position: queueNumber),
      PageTranscriptionRunning() => t.docs.transcription.status.streaming,
      PageTranscriptionResumed() => t.docs.viewer.details.resuming,
      PageTranscriptionRetrying(:final attempts, :final maxAttempts) =>
        t.docs.transcription.status.retryAttempt(
          attempt: attempts,
          max: maxAttempts,
        ),
      PageTranscriptionCancelled() => t.docs.transcription.status.cancelled,
      PageTranscriptionDead() => t.docs.transcription.errors.failedTitle,
      PageTranscriptionSucceeded() => t.docs.transcription.actions.view,
    };

    return Text(
      label,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
