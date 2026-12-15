import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_day.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/models/streak_calculator.dart';
import 'package:my_reviewer/src/features/learn/ui/generate_quiz_flow.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker_sheet.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:provider/provider.dart';

class LearnMainScreen extends StatelessWidget {
  const LearnMainScreen({
    super.key,
    this.onOpenDeck,
  });

  /// Hook for navigating to the deck detail / player screen once wired.
  final void Function(QuizDeck deck)? onOpenDeck;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LearnMainController>(
      create: (_) => getIt<LearnMainController>(),
      child: _LearnMainView(onOpenDeck: onOpenDeck),
    );
  }
}

class _LearnMainView extends StatelessWidget {
  const _LearnMainView({this.onOpenDeck});

  final void Function(QuizDeck deck)? onOpenDeck;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.learn.main.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: t.learn.generate.title,
            onPressed: () => unawaited(QuizSourcePickerFlow.run(context)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppPadding.all),
        children: [
          const _DailyProgressCard(),
          const SizedBox(height: AppSpacing.md),
          _GenerationJobsSection(onOpenDeckById: _openDeckById),
          _DecksSection(onOpenDeck: onOpenDeck),
        ],
      ),
    );
  }

  void _openDeckById(BuildContext context, String deckId) {
    final decks = context.read<LearnMainController>().decks;
    for (final summary in decks) {
      if (summary.deck.id == deckId) {
        onOpenDeck?.call(summary.deck);
        return;
      }
    }
  }
}

// ---- Daily Goal Ring + 7-Day Strip + Streak --------------------------------

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard();

  @override
  Widget build(BuildContext context) {
    final dailyGoal = context.select<SettingsController, int>(
      (c) => c.dailyGoal,
    );
    final today = context.select<LearnMainController, DailyQuizActivity>(
      (c) => c.todayActivity,
    );
    final recentDays =
        context.select<LearnMainController, List<DailyQuizActivity>>(
      (c) => c.recentDays,
    );
    final streak = context.select<LearnMainController, StreakSummary>(
      (c) => c.streak,
    );

    final progress =
        dailyGoal <= 0 ? 0.0 : (today.answered / dailyGoal).clamp(0.0, 1.0);
    final goalMet = today.answered >= dailyGoal;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strings = t.learn.main.progress;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppPadding.all),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        color: goalMet
                            ? colorScheme.tertiary
                            : colorScheme.primary,
                      ),
                      Text(
                        '${today.answered}/$dailyGoal',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goalMet ? strings.goalCompleted : strings.todayGoal,
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.answeredSummary(
                          answered: today.answered,
                          goal: dailyGoal,
                        ),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StreakBadge(streak: streak),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final day in recentDays)
                  _DayMiniRing(
                    activity: day,
                    dailyGoal: dailyGoal,
                    isToday: day.day == today.day,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak});

  final StreakSummary streak;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final active = streak.currentStreak > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 18,
            color: active
                ? colorScheme.onTertiaryContainer
                : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            '${streak.currentStreak}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: active
                      ? colorScheme.onTertiaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _DayMiniRing extends StatelessWidget {
  const _DayMiniRing({
    required this.activity,
    required this.dailyGoal,
    required this.isToday,
  });

  final DailyQuizActivity activity;
  final int dailyGoal;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    // Past days' rings use today's goal.
    final progress = dailyGoal <= 0
        ? 0.0
        : (activity.answered / dailyGoal).clamp(0.0, 1.0);
    final weekdayIndex = QuizDay.parse(activity.day).weekday; // 1 = Mon .. 7 = Sun
    const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 3,
            backgroundColor: colorScheme.surfaceContainerHighest,
            color: progress >= 1.0
                ? colorScheme.tertiary
                : colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          weekdayLabels[weekdayIndex - 1],
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                color: isToday
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

// ---- Quiz Generation Queue Cards -------------------------------------------

class _GenerationJobsSection extends StatelessWidget {
  const _GenerationJobsSection({required this.onOpenDeckById});

  final void Function(BuildContext context, String deckId) onOpenDeckById;

  @override
  Widget build(BuildContext context) {
    final jobs = context.select<LearnMainController, List<JobModel>>(
      (c) => c.generationJobs,
    );

    if (jobs.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.learn.main.generationQueue.title,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final job in jobs) ...[
            _GenerationJobCard(
              job: job,
              onOpenDeckById: onOpenDeckById,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _GenerationJobCard extends StatelessWidget {
  const _GenerationJobCard({
    required this.job,
    required this.onOpenDeckById,
  });

  final JobModel job;
  final void Function(BuildContext context, String deckId) onOpenDeckById;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<LearnMainController>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strings = t.learn.main.generationQueue;

    QuizGenerationJobPayload? payload;
    try {
      payload = QuizGenerationJobPayload.fromRawJson(job.payload);
    } catch (_) {}

    QuizGenerationJobResult? result;
    if (job.status == JobStatus.succeeded &&
        job.partialOutput != null &&
        job.partialOutput!.isNotEmpty) {
      try {
        result = QuizGenerationJobResult.fromRawJson(job.partialOutput!);
      } catch (_) {}
    }

    final title = result?.deckName ??
        payload?.deckName ??
        strings.defaultJobTitle(count: payload?.questionCount ?? 0);

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _JobStatusLeading(status: job.status),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    switch (job.status) {
                      JobStatus.queued when job.lastError != null =>
                        strings.retrying(
                          attempt: job.attempts,
                          max: job.maxAttempts,
                        ),
                      JobStatus.queued => strings.queued,
                      JobStatus.running => strings.generating,
                      JobStatus.succeeded => strings.succeeded(
                          created: result?.questionsCreated ?? 0,
                        ),
                      JobStatus.dead => job.lastError ?? strings.failed,
                      JobStatus.cancelled => strings.cancelled,
                    },
                    style: textTheme.bodySmall?.copyWith(
                      color: job.status == JobStatus.dead
                          ? colorScheme.error
                          : colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (job.isActive)
              IconButton(
                tooltip: t.common.actions.cancel,
                icon: const Icon(Icons.close),
                onPressed: () =>
                    unawaited(controller.cancelGenerationJob(job.id)),
              )
            else if (job.status == JobStatus.dead) ...[
              TextButton(
                onPressed: () =>
                    unawaited(controller.retryGenerationJob(job.id)),
                child: Text(t.common.actions.retry),
              ),
              IconButton(
                tooltip: t.common.actions.dismiss,
                icon: const Icon(Icons.close),
                onPressed: () =>
                    unawaited(controller.dismissGenerationJob(job.id)),
              ),
            ] else if (job.status == JobStatus.succeeded) ...[
              if (result?.deckId != null)
                TextButton(
                  onPressed: () {
                    final deckId = result!.deckId!;
                    unawaited(controller.dismissGenerationJob(job.id));
                    onOpenDeckById(context, deckId);
                  },
                  child: Text(strings.openDeck),
                ),
              IconButton(
                tooltip: t.common.actions.dismiss,
                icon: const Icon(Icons.close),
                onPressed: () =>
                    unawaited(controller.dismissGenerationJob(job.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _JobStatusLeading extends StatelessWidget {
  const _JobStatusLeading({required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return switch (status) {
      JobStatus.queued => Icon(
          Icons.schedule_rounded,
          color: colorScheme.primary,
        ),
      JobStatus.running => const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
        ),
      JobStatus.succeeded => Icon(
          Icons.check_circle_rounded,
          color: colorScheme.tertiary,
        ),
      JobStatus.dead => Icon(
          Icons.error_outline_rounded,
          color: colorScheme.error,
        ),
      JobStatus.cancelled => Icon(
          Icons.cancel_outlined,
          color: colorScheme.onSurfaceVariant,
        ),
    };
  }
}

// ---- Decks Section ---------------------------------------------------------

class _DecksSection extends StatelessWidget {
  const _DecksSection({this.onOpenDeck});

  final void Function(QuizDeck deck)? onOpenDeck;

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<LearnMainController, bool>(
      (c) => c.isLoadingDecks,
    );
    final decks = context.select<LearnMainController, List<DeckSummary>>(
      (c) => c.decks,
    );

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (decks.isEmpty) {
      return const _EmptyDecksCard();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.learn.main.decks.sectionTitle(n: decks.length),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final summary in decks) ...[
          _DeckCard(
            summary: summary,
            onTap: onOpenDeck == null ? null : () => onOpenDeck!(summary.deck),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _EmptyDecksCard extends StatelessWidget {
  const _EmptyDecksCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final strings = t.learn.main.empty;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.style_outlined,
              size: 48,
              color: colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              strings.title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              strings.subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () => unawaited(QuizSourcePickerFlow.run(context)),
              icon: const Icon(Icons.auto_awesome),
              label: Text(strings.cta),
            ),
          ],
        ),
      ),
    );
  }
}

enum _DeckCardAction { addGeneratedQuestions, delete }

class _DeckCard extends StatelessWidget {
  const _DeckCard({
    required this.summary,
    this.onTap,
  });

  final DeckSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final deck = summary.deck;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: _DeckCoverAvatar(cover: deck.cover),
        title: Text(
          deck.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (deck.description != null && deck.description!.isNotEmpty)
              Text(
                deck.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 2),
            Text(
              t.learn.main.decks.questionCount(n: summary.questionCount),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<_DeckCardAction>(
          onSelected: (action) => unawaited(_handleAction(context, action)),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: _DeckCardAction.addGeneratedQuestions,
              child: Text(t.learn.main.decks.actions.generateMore),
            ),
            PopupMenuItem(
              value: _DeckCardAction.delete,
              child: Text(t.common.actions.delete),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    _DeckCardAction action,
  ) async {
    switch (action) {
      case _DeckCardAction.addGeneratedQuestions:
        await QuizSourcePickerFlow.runForDeck(context, targetDeckId: summary.deck.id);
      case _DeckCardAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(t.learn.main.decks.deleteDialog.title),
            content: Text(
              t.learn.main.decks.deleteDialog.message(name: summary.deck.name),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(t.common.actions.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(t.common.actions.delete),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          await context.read<LearnMainController>().deleteDeck(summary.deck.id);
        }
    }
  }
}

class _DeckCoverAvatar extends StatelessWidget {
  const _DeckCoverAvatar({this.cover});

  final DeckCover? cover;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final current = cover;

    if (current != null && current.kind == DeckCoverKind.image) {
      final absPath =
          getIt<IFileStorageService>().resolveAbsolutePath(current.reference);
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(absPath),
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _defaultAvatar(colorScheme),
        ),
      );
    }

    return _defaultAvatar(colorScheme);
  }

  Widget _defaultAvatar(ColorScheme colorScheme) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.quiz_outlined,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}