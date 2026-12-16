import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/jobs_controller.dart';
import 'package:my_reviewer/src/features/settings/ui/jobs/empty_jobs_view.dart';
import 'package:my_reviewer/src/features/settings/ui/jobs/job_filter_bar.dart';
import 'package:my_reviewer/src/features/settings/ui/jobs/job_list_card.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:provider/provider.dart';

enum _JobsAppBarAction { clearFinished }

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<JobsController, bool>((c) => c.isLoading);
    final jobs = context.select<JobsController, List<JobModel>>(
      (c) => c.filteredJobs,
    );
    final hasFinished = context.select<JobsController, bool>(
      (c) => c.hasFinishedJobs,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(t.settings.jobs.title),
        actions: [
          if (hasFinished)
            PopupMenuButton<_JobsAppBarAction>(
              onSelected: (action) {
                switch (action) {
                  case _JobsAppBarAction.clearFinished:
                    unawaited(
                      context.read<JobsController>().clearFinishedJobs(),
                    );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _JobsAppBarAction.clearFinished,
                  child: Text(t.settings.jobs.actions.clearFinished),
                ),
              ],
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: JobFilterBar()),
          if (isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          else if (jobs.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyJobsView(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppPadding.all,
                AppSpacing.xs,
                AppPadding.all,
                AppPadding.all,
              ),
              sliver: SliverList.separated(
                itemCount: jobs.length,
                itemBuilder: (context, index) => JobListCard(job: jobs[index]),
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
              ),
            ),
        ],
      ),
    );
  }
}
