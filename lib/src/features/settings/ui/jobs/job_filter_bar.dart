import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/jobs_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class JobFilterBar extends StatelessWidget {
  const JobFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.select<JobsController, JobFilter>((c) => c.filter);
    final counts = context.select<JobsController, Map<JobFilter, int>>(
      (c) => {for (final f in JobFilter.values) f: c.countFor(f)},
    );

    final labels = t.settings.jobs.filters;

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppPadding.all,
          vertical: AppSpacing.xs,
        ),
        itemCount: JobFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final value = JobFilter.values[index];
          final label = switch (value) {
            JobFilter.all => labels.all,
            JobFilter.active => labels.active,
            JobFilter.failed => labels.failed,
            JobFilter.completed => labels.completed,
          };
          final count = counts[value] ?? 0;

          return FilterChip(
            selected: selected == value,
            label: Text('$label ($count)'),
            onSelected: (_) => context.read<JobsController>().setFilter(value),
          );
        },
      ),
    );
  }
}
