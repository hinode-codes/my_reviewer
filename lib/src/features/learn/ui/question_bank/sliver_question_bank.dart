import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/bank_question_detail_dialog.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class SliverQuestionBank extends StatelessWidget {
  const SliverQuestionBank({super.key});

  @override
  Widget build(BuildContext context) {
    final questions = context
        .select<QuestionBankController, List<QuizQuestion>>((c) => c.questions);
    final controller = context.read<QuestionBankController>();
    final copy = t.learn.questionBank;

    final entries = questions.isEmpty
        ? const <QuestionShelfEntry>[]
        : controller.buildSliverEntries(uncategorizedLabel: copy.uncategorized);

    return SliverCategorizedQuestionShelves(
      entries: entries,
      emptySliver: SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              copy.empty,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
      onTapQuestion: (question, categoryName) => unawaited(
        BankQuestionDetailDialog.show(
          context,
          question: question,
          categoryName: categoryName,
        ),
      ),
    );
  }
}
