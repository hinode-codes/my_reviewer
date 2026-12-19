import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class TranscriptionLoadingView extends StatelessWidget {
  const TranscriptionLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator.adaptive(
        semanticsLabel: t.common.status.loading,
      ),
    );
  }
}

class TranscriptionLoadFailedView extends StatelessWidget {
  const TranscriptionLoadFailedView({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: TranscriptionUiConstants.viewPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_outlined,
              size: TranscriptionUiConstants.statusIconSize,
              color: scheme.error,
            ),
            const SizedBox(height: 8),
            Text(
              t.docs.transcription.errors.failedToLoadView,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: TranscriptionUiConstants.retrySpacing),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(t.common.actions.retry),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                // Selectable so the message can be copied into a bug report.
                child: SelectableText(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TranscriptionNoneView extends StatelessWidget {
  const TranscriptionNoneView({super.key, required this.docId});

  final String docId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tr = t.docs.transcription;

    return Center(
      child: Padding(
        padding: TranscriptionUiConstants.viewPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.text_snippet_outlined,
              size: TranscriptionUiConstants.emptyIconSize,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              tr.empty.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              tr.empty.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                final controller = context.read<PageViewerController>();
                final doc = controller.loaded.entries
                    .where((e) => e.value.id == docId)
                    .first;
                final transcriptionController = context
                    .read<PageViewerTranscriptionController>();

                unawaited(
                  transcriptionController.enqueue(doc.value).catchError((
                    Object err,
                  ) {
                    if (!context.mounted) {
                      return;
                    }

                    messenger.showSnackBar(
                      SnackBar(content: Text(tr.errors.failedTitle)),
                    );
                  }),
                );
              },
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(tr.actions.start),
            ),
          ],
        ),
      ),
    );
  }
}
