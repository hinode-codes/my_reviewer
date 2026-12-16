import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/daily_progress_card.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/decks_section.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker_sheet.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class LearnMainScreen extends StatelessWidget {
  const LearnMainScreen({super.key, this.onOpenDeck});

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
}
