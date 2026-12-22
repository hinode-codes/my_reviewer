import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/manage_categories_sheet.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/minimum_deck_block_dialog.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/sliver_question_bank.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_actions.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_pop_scope.dart';
import 'package:provider/provider.dart';

class QuestionBankScreen extends StatelessWidget {
  const QuestionBankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<QuestionBankController, bool>(
      (c) => c.isLoading,
    );
    final selection = context.read<QuestionBankController>().selection;

    return SelectionPopScope(
      selection: selection,
      child: Scaffold(
        appBar: _QuestionBankAppBar(
          onManageCategoriesPressed: () =>
              unawaited(ManageCategoriesSheet.show(context)),
          onAddPressed: () => unawaited(_handleAddQuestion(context)),
          onToggleSelectAll: () => _toggleSelectAll(context),
          onDeletePressed: () => unawaited(_deleteSelectedQuestions(context)),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : const CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.only(top: 16),
                    sliver: SliverQuestionBank(),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
      ),
    );
  }

  Future<void> _handleAddQuestion(BuildContext context) async {
    final controller = context.read<QuestionBankController>();
    final created = await const LearnQuestionCreateRouteData().push<bool>(
      context,
    );
    if (created == true && context.mounted) {
      await controller.reload();
    }
  }

  void _toggleSelectAll(BuildContext context) {
    final controller = context.read<QuestionBankController>();
    final selection = controller.selection;
    final questions = controller.questions;
    if (questions.isEmpty) return;

    final selectedIds = {for (final q in selection.selectedItems) q.id};
    final allSelected = questions.every((q) => selectedIds.contains(q.id));

    for (final question in questions) {
      final isSelected = selectedIds.contains(question.id);
      if (isSelected == allSelected) {
        selection.tap(question);
      }
    }
  }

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
}

class _QuestionBankAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _QuestionBankAppBar({
    required this.onManageCategoriesPressed,
    required this.onAddPressed,
    required this.onToggleSelectAll,
    required this.onDeletePressed,
  });

  final VoidCallback onManageCategoriesPressed;
  final VoidCallback onAddPressed;
  final VoidCallback onToggleSelectAll;
  final VoidCallback onDeletePressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final selection = context.read<QuestionBankController>().selection;
    final questions = context
        .select<QuestionBankController, List<QuizQuestion>>((c) => c.questions);
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) {
        if (!selection.mode.isActive) {
          return AppBar(
            title: Text(t.learn.questionBank.title),
            actions: [
              IconButton(
                icon: const Icon(Icons.category_outlined),
                tooltip: 'Manage categories',
                onPressed: onManageCategoriesPressed,
              ),
              IconButton(
                icon: const Icon(Icons.add_outlined),
                tooltip: t.learn.questionBank.addQuestionTooltip,
                onPressed: onAddPressed,
              ),
            ],
          );
        }

        final selectedIds = {for (final q in selection.selectedItems) q.id};
        final selectedCount = selectedIds.length;
        final allSelected =
            questions.isNotEmpty &&
            questions.every((q) => selectedIds.contains(q.id));

        return AppBar(
          backgroundColor: colorScheme.surfaceContainerHighest,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: t.common.actions.close,
            onPressed: selection.exitSelectionMode,
          ),
          title: Text('$selectedCount selected'),
          actions: [
            IconButton(
              icon: Icon(
                allSelected ? Icons.deselect_rounded : Icons.select_all_rounded,
              ),
              tooltip: allSelected ? 'Deselect all' : 'Select all',
              onPressed: questions.isEmpty ? null : onToggleSelectAll,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete selected',
              color: selectedCount == 0 ? null : colorScheme.error,
              onPressed: selectedCount == 0 ? null : onDeletePressed,
            ),
          ],
        );
      },
    );
  }
}
