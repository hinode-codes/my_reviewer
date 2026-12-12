import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/transcription_markdown_body.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class TranscriptionCancelledView extends StatelessWidget {
  const TranscriptionCancelledView({
    super.key,
    required this.docId,
    required this.state,
  });

  final String docId;
  final PageTranscriptionCancelled state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tr = t.docs.transcription;

    return SelectionArea(
      child: SingleChildScrollView(
        padding: TranscriptionUiConstants.contentPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectionContainer.disabled(
              child: _BannerCard(
                icon: Icons.cancel_outlined,
                color: scheme.onSurfaceVariant,
                title: tr.status.cancelled,
                actionLabel: tr.actions.retry,
                onAction: () {
                  final messenger = ScaffoldMessenger.of(context);
                  final transcriptionController = context
                      .read<PageViewerTranscriptionController>();

                  unawaited(
                    transcriptionController.requeue(state.jobId).catchError((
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
              ),
            ),
            if (state.partialOutput.isNotEmpty) ...[
              const SizedBox(height: 16),
              TranscriptionMarkdownBody(data: state.partialOutput, muted: true),
            ],
          ],
        ),
      ),
    );
  }
}

class TranscriptionDeadView extends StatelessWidget {
  const TranscriptionDeadView({
    super.key,
    required this.docId,
    required this.state,
  });

  final String docId;
  final PageTranscriptionDead state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tr = t.docs.transcription;

    return SelectionArea(
      child: SingleChildScrollView(
        padding: TranscriptionUiConstants.contentPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectionContainer.disabled(
              child: _BannerCard(
                icon: Icons.error_outline_rounded,
                color: scheme.error,
                title: tr.errors.failedTitle,
                subtitle: state.errorMessage,
                actionLabel: tr.actions.retry,
                onAction: () {
                  final messenger = ScaffoldMessenger.of(context);
                  final transcriptionController = context
                      .read<PageViewerTranscriptionController>();

                  unawaited(
                    transcriptionController
                        .requeue(
                          state.jobId,
                          resetProgress: state.partialOutput.isEmpty,
                        )
                        .catchError((Object err) {
                          if (!context.mounted) {
                            return;
                          }
                          messenger.showSnackBar(
                            SnackBar(content: Text(tr.errors.failedTitle)),
                          );
                        }),
                  );
                },
              ),
            ),
            if (state.partialOutput.isNotEmpty) ...[
              const SizedBox(height: 16),
              TranscriptionMarkdownBody(data: state.partialOutput, muted: true),
            ],
          ],
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: TranscriptionUiConstants.bannerPadding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(
          TranscriptionUiConstants.bannerRadius,
        ),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: TranscriptionUiConstants.bannerIconSize,
          ),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 10,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: TranscriptionUiConstants.chipGap),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onAction, child: Text(actionLabel)),
          ),
        ],
      ),
    );
  }
}
