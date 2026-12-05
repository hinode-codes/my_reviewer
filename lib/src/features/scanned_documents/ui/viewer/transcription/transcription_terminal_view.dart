import 'dart:async';

// ignore: implementation_imports
import 'package:flutter/src/material/theme_data.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart' hide ThemeData;
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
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
            _BannerCard(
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
            if (state.partialOutput.isNotEmpty) ...[
              const SizedBox(height: 16),
              _PartialTranscriptionMarkdown(data: state.partialOutput),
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
            _BannerCard(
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
            if (state.partialOutput.isNotEmpty) ...[
              const SizedBox(height: 16),
              _PartialTranscriptionMarkdown(data: state.partialOutput),
            ],
          ],
        ),
      ),
    );
  }
}

class _PartialTranscriptionMarkdown extends StatelessWidget {
  const _PartialTranscriptionMarkdown({required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mutedTextColor = scheme.onSurface.withValues(alpha: 0.75);

    return MarkdownBody(
      data: data,
      extensionSet: md.ExtensionSet.gitHubWeb,
      selectable: false,
      styleSheet: MarkdownStyleSheet.fromTheme(theme as ThemeData).copyWith(
        p: theme.textTheme.bodyLarge?.copyWith(
          height: TranscriptionUiConstants.transcriptionLineHeight,
          color: mutedTextColor,
        ),
        listBullet: theme.textTheme.bodyLarge?.copyWith(color: mutedTextColor),
        blockquoteDecoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          border: Border(left: BorderSide(color: scheme.primary, width: 2)),
        ),
        codeblockDecoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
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
