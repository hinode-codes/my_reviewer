import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class JobStatusBadge extends StatelessWidget {
  const JobStatusBadge({
    super.key,
    required this.status,
    required this.attempts,
    required this.maxAttempts,
    required this.hasError,
  });

  final JobStatus status;
  final int attempts;
  final int maxAttempts;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final strings = t.settings.jobs.status;

    final (label, bg, fg) = switch (status) {
      JobStatus.queued when hasError => (
        strings.retrying(attempt: attempts, max: maxAttempts),
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
      ),
      JobStatus.queued => (
        strings.queued,
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
      ),
      JobStatus.running => (
        strings.running,
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
      ),
      JobStatus.succeeded => (
        strings.succeeded,
        colorScheme.tertiaryContainer,
        colorScheme.onTertiaryContainer,
      ),
      JobStatus.dead => (
        strings.dead,
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
      ),
      JobStatus.cancelled => (
        strings.cancelled,
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
