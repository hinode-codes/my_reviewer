import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/daily_progress_card.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/decks_section.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

enum _LearnMainAction { viewAllQuestions, help }

class LearnMainScreen extends StatelessWidget {
  const LearnMainScreen({super.key, this.onOpenDeck});

  final void Function(QuizDeck deck)? onOpenDeck;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.learn.main.title),
        actions: [
          PopupMenuButton<_LearnMainAction>(
            onSelected: (action) => unawaited(_handleAction(context, action)),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _LearnMainAction.viewAllQuestions,
                child: Text(t.learn.main.actions.viewAllQuestions),
              ),
              PopupMenuItem(
                value: _LearnMainAction.help,
                child: Text(t.learn.main.actions.help),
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
            title: Text(copy.title),
            content: Text(copy.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(t.common.actions.close),
              ),
            ],
          ),
        );
    }
  }
}
