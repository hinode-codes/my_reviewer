import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/question_detail_dialog.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

export 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart'
    show QuestionDifficultyDisplay;

class SliverCategorizedQuestions extends StatelessWidget {
  const SliverCategorizedQuestions({super.key});

  @override
  Widget build(BuildContext context) {
    final questions = context.select<DeckEditController, List<QuizQuestion>>(
      (c) => c.deckQuestions,
    );
    final controller = context.read<DeckEditController>();
    final copy = t.learn.deckEdit.questionsSection;

    final entries = questions.isEmpty
        ? const <QuestionShelfEntry>[]
        : controller.buildSliverEntries(uncategorizedLabel: copy.uncategorized);

    return SliverCategorizedQuestionShelves(
      entries: entries,
      emptySliver: SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        sliver: SliverToBoxAdapter(
          child: Text(
            copy.empty(min: DeckEditController.minQuestionsRequired),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
      onTapQuestion: (question, categoryName) => unawaited(
        QuestionDetailDialog.show(
          context,
          question: question,
          categoryName: categoryName,
        ),
      ),
    );
  }
}
