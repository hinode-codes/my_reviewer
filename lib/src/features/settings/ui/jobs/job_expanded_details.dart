import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';

class JobExpandedDetails extends StatelessWidget {
  const JobExpandedDetails({super.key, required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strings = t.settings.jobs.details;
    final hasError = job.lastError != null && job.lastError!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 20),
        if (hasError) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.errorContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colorScheme.error.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 16,
                      color: colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        strings.errorLabel,
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onErrorContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: colorScheme.onErrorContainer,
                      ),
                      onPressed: () => unawaited(_copyError(context)),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: Text(t.settings.jobs.actions.copyError),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SelectableText(
                  job.lastError!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _DetailRow(label: strings.jobId, value: job.id, selectable: true),
        _DetailRow(
          label: strings.type,
          value: switch (job.type) {
            JobType.ocr => t.settings.jobs.types.ocr,
            JobType.quizGeneration => t.settings.jobs.types.quizGeneration,
          },
        ),
        _DetailRow(
          label: strings.attempts,
          value: '${job.attempts} / ${job.maxAttempts}',
        ),
        _DetailRow(
          label: strings.createdAt,
          value: _formatTimestamp(job.createdAt),
        ),
        if (job.updatedAt != null)
          _DetailRow(
            label: strings.updatedAt,
            value: _formatTimestamp(job.updatedAt!),
          ),
        if (job.status == JobStatus.queued)
          _DetailRow(
            label: strings.runAfter,
            value: _formatTimestamp(job.runAfter),
          ),
        if (job.elapsedMs > 0)
          _DetailRow(
            label: strings.elapsed,
            value: _formatElapsed(job.elapsedMs),
          ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          strings.payload,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SelectableText(
            _prettyJson(job.payload),
            style: textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copyError(BuildContext context) async {
    final errorText = job.lastError;
    if (errorText == null) return;
    await Clipboard.setData(ClipboardData(text: errorText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.settings.jobs.actions.copiedError)),
    );
  }

  static String _prettyJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
      return raw;
    }
  }

  static String _formatTimestamp(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }

  static String _formatElapsed(int ms) {
    if (ms < 1000) return '${ms}ms';
    final seconds = ms / 1000;
    if (seconds < 60) return '${seconds.toStringAsFixed(1)}s';
    final minutes = seconds ~/ 60;
    final remSeconds = (seconds % 60).round();
    return '${minutes}m ${remSeconds}s';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.selectable = false,
  });

  final String label;
  final String value;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: selectable
                ? SelectableText(
                    value,
                    style: textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  )
                : Text(value, style: textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
