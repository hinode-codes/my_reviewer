import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/bank_question_detail_dialog.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/minimum_deck_block_dialog.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_actions.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_header.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_tile.dart';
import 'package:provider/provider.dart';

class SliverQuestionBank extends StatelessWidget {
  const SliverQuestionBank({super.key});

  Future<void> _deleteSelectedQuestions(BuildContext context) async {
    final controller = context.read<QuestionBankController>();
    final selected = controller.selection.selectedItems;
    if (selected.isEmpty) return;

    final violations = await controller.findMinimumDeckViolations([
      for (final q in selected) q.id,
    ]);
    if (!context.mounted) return;

    if (violations.isNotEmpty) {
      await MinimumDeckBlockDialog.show(context, violations: violations);
      return;
    }

    final deleteCopy = t.learn.questionBank.deleteSelectedDialog;
    await confirmAndDeleteStats<int>(
      context,
      prompt: DeletePromptCopy(
        title: deleteCopy.title(n: selected.length),
        message: deleteCopy.message(n: selected.length),
      ),
      buildTask: () => controller.prepareDeleteSelectedTask(selected),
      onSucceeded: controller.selection.exitSelectionMode,
    );
  }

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
            // Match categorized_question_shelves.dart horizontal padding once confirmed.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: StatsSelectionHeader(
              title: copy.sectionTitle,
              selection: selection,
              onDeletePressed: () =>
                  unawaited(_deleteSelectedQuestions(context)),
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
