import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';

import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/daily_progress_card.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/decks_section.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/focus_area_card.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/monthly_streak_calendar_sheet.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

enum _LearnMainAction { viewAllQuestions, help }

class LearnMainScreen extends StatelessWidget {
  const LearnMainScreen({super.key, this.onOpenDeck, this.onRetryMissed});

  final void Function(QuizDeck deck)? onOpenDeck;
  final void Function(List<QuizQuestion> questions)? onRetryMissed;

  @override
  Widget build(BuildContext context) {
    final hasMissedQuestions = context.select<LearnMainController, bool>(
      (c) => c.missedQuestionCount > 0,
    );
    final today = context.select<LearnMainController, DailyQuizActivity>(
      (c) => c.todayActivity,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(t.learn.main.title),
        centerTitle: true,
        leading: IconButton(
          tooltip: t.learn.main.progress.calendarTitle,
          icon: const Icon(Icons.calendar_month_outlined),
          onPressed: () => unawaited(
            MonthlyStreakCalendarSheet.show(
              context,
              initialSelectedDay: today.day,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: t.learn.main.stats.title,
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () => const LearnStatsRouteData().go(context),
          ),
          PopupMenuButton<_LearnMainAction>(
            onSelected: (action) => unawaited(_handleAction(context, action)),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _LearnMainAction.viewAllQuestions,
                child: Row(
                  children: [
                    Icon(Icons.question_mark_outlined),
                    SizedBox(width: 8),
                    Text(t.learn.main.actions.viewAllQuestions),
                  ],
                ),
              ),
              PopupMenuItem(
                value: _LearnMainAction.help,
                child: Row(
                  children: [
                    Icon(Icons.help_outline),
                    SizedBox(width: 8),
                    Text(t.learn.main.actions.help),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppPadding.all,
              AppPadding.all,
              AppPadding.all,
              AppSpacing.md,
            ),
            sliver: SliverToBoxAdapter(child: DailyProgressCard()),
          ),
          if (hasMissedQuestions)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppPadding.all,
                0,
                AppPadding.all,
                AppSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: FocusAreaCard(onRetryMissed: onRetryMissed),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppPadding.all,
              0,
              AppPadding.all,
              AppPadding.all,
            ),
            sliver: DecksSection(onOpenDeck: onOpenDeck),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    _LearnMainAction action,
  ) async {
    switch (action) {
      case _LearnMainAction.viewAllQuestions:
        const LearnQuestionsRouteData().go(context);
      case _LearnMainAction.help:
        final copy = t.learn.main.helpDialog;
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Row(
              children: [
                IconButton(
                  tooltip: t.common.actions.close,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(copy.title)),
              ],
            ),
            content: Text(copy.message),
          ),
        );
    }
  }
}
