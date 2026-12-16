import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/settings/controllers/jobs_controller.dart';
import 'package:my_reviewer/src/features/settings/ui/jobs/job_expanded_details.dart';
import 'package:my_reviewer/src/features/settings/ui/jobs/job_status_badge.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:provider/provider.dart';

class JobListCard extends StatelessWidget {
  const JobListCard({super.key, required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    final expanded = context.select<JobsController, bool>(
      (c) => c.isExpanded(job.id),
    );
    final controller = context.read<JobsController>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final actions = t.settings.jobs.actions;

    final hasError = job.lastError != null && job.lastError!.isNotEmpty;
    final summary = _describeJob(job);

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: job.status == JobStatus.dead
              ? colorScheme.error.withValues(alpha: 0.45)
              : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: () => controller.toggleExpanded(job.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _JobLeadingIcon(job: job),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.title,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (summary.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            summary.subtitle!,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 6),
                        JobStatusBadge(
                          status: job.status,
                          attempts: job.attempts,
                          maxAttempts: job.maxAttempts,
                          hasError: hasError,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: expanded
                        ? actions.hideDetails
                        : actions.showDetails,
                    icon: Icon(
                      expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                    onPressed: () => controller.toggleExpanded(job.id),
                  ),
                ],
              ),
              if (hasError && !expanded) ...[
                const SizedBox(height: 8),
                Text(
                  job.lastError!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (job.isActive)
                    TextButton.icon(
                      onPressed: () => unawaited(controller.cancelJob(job.id)),
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: Text(actions.cancel),
                    )
                  else ...[
                    if (job.status == JobStatus.dead ||
                        job.status == JobStatus.cancelled)
                      TextButton.icon(
                        onPressed: () => unawaited(controller.retryJob(job)),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(actions.retry),
                      ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: () => unawaited(controller.removeJob(job.id)),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(actions.remove),
                    ),
                  ],
                ],
              ),
              if (expanded) JobExpandedDetails(job: job),
            ],
          ),
        ),
      ),
    );
  }

  ({String title, String? subtitle}) _describeJob(JobModel job) {
    final types = t.settings.jobs.types;

    switch (job.type) {
      case JobType.ocr:
        OcrJobPayload? payload;
        try {
          payload = OcrJobPayload.fromRawJson(job.payload);
        } catch (_) {}
        return (title: types.ocr, subtitle: payload?.docId);

      case JobType.quizGeneration:
        QuizGenerationJobPayload? payload;
        try {
          payload = QuizGenerationJobPayload.fromRawJson(job.payload);
        } catch (_) {}

        QuizGenerationJobResult? result;
        final rawResult = job.finalOutput ?? job.partialOutput;
        if (job.status == JobStatus.succeeded &&
            rawResult != null &&
            rawResult.isNotEmpty) {
          try {
            result = QuizGenerationJobResult.fromRawJson(rawResult);
          } catch (_) {}
        }

        final title =
            result?.deckName ?? payload?.deckName ?? types.quizGeneration;
        final subtitle = result != null
            ? t.settings.jobs.quizSucceeded(created: result.questionsCreated)
            : payload != null
            ? t.learn.generate.questionCount(n: payload.questionCount)
            : null;
        return (title: title, subtitle: subtitle);
    }
  }
}

class _JobLeadingIcon extends StatelessWidget {
  const _JobLeadingIcon({required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (job.status == JobStatus.running) {
      return const Padding(
        padding: EdgeInsets.only(top: 2),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
        ),
      );
    }

    final icon = switch (job.type) {
      JobType.ocr => Icons.document_scanner_outlined,
      JobType.quizGeneration => Icons.quiz_outlined,
    };

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: job.status == JobStatus.dead
            ? colorScheme.errorContainer
            : colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 18,
        color: job.status == JobStatus.dead
            ? colorScheme.onErrorContainer
            : colorScheme.onPrimaryContainer,
      ),
    );
  }
}
