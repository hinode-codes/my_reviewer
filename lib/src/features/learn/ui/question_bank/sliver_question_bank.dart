import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/bank_question_detail_dialog.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_tile.dart';
import 'package:provider/provider.dart';

class SliverQuestionBank extends StatelessWidget {
  const SliverQuestionBank({super.key});

  @override
  Widget build(BuildContext context) {
    final questions = context
        .select<QuestionBankController, List<QuizQuestion>>((c) => c.questions);
    final controller = context.read<QuestionBankController>();
    final selection = controller.selection;
    final copy = t.learn.questionBank;

    if (questions.isEmpty) {
      return SliverFillRemaining(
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
      );
    }

    final entries = controller.buildSliverEntries(
      uncategorizedLabel: copy.uncategorized,
    );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text(
              copy.sectionTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: selection,
          builder: (context, _) {
            final isSelectionActive = selection.mode.isActive;

            return SliverCategorizedQuestionShelves(
              entries: entries,
              emptySliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
              isSelectionActive: isSelectionActive,
              onTapQuestion: (question, categoryName) {
                if (isSelectionActive) {
                  selection.tap(question);
                  return;
                }
                unawaited(
                  BankQuestionDetailDialog.show(
                    context,
                    question: question,
                    categoryName: categoryName,
                  ),
                );
              },
              questionWrapper: (context, question, tile) => SelectionTile(
                selection: selection.selectionOf(question),
                padding: EdgeInsets.zero,
                overlayBorder: true,
                badgeTop: AppSpacing.sm,
                badgeRight: AppSpacing.sm,
                handleTapWhenUnavailable: false,
                onTap: () => selection.tap(question),
                onLongPress: () => selection.longPress(question),
                child: tile,
              ),
            );
          },
        ),
      ],
    );
  }
}
