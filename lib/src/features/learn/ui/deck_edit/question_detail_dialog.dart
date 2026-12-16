import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/question_detail_dialog_shell.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

class QuestionDetailDialog extends StatelessWidget {
  const QuestionDetailDialog({
    super.key,
    required this.question,
    required this.categoryName,
    required this.controller,
  });

  final QuizQuestion question;
  final String categoryName;
  final DeckEditController controller;

  static Future<void> show(
    BuildContext context, {
    required QuizQuestion question,
    required String categoryName,
  }) {
    final controller = context.read<DeckEditController>();
    return showDialog<void>(
      context: context,
      builder: (_) => QuestionDetailDialog(
        question: question,
        categoryName: categoryName,
        controller: controller,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.learn.deckEdit.questionDialog;

    return QuestionDetailDialogShell(
      question: question,
      categoryName: categoryName,
      owningDecksFuture: controller.getOwningDecks(question.id),
      headerActions: [
        IconButton(
          tooltip: copy.editQuestionTooltip,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => unawaited(_handleEditQuestion(context)),
        ),
        IconButton(
          tooltip: copy.removeFromDeckTooltip,
          icon: const Icon(Icons.playlist_remove_rounded),
          onPressed: () => unawaited(_handleRemoveFromDeck(context)),
          color: Theme.of(context).colorScheme.error,
        ),
      ],
    );
  }

  Future<void> _handleRemoveFromDeck(BuildContext context) async {
    final copy = t.learn.deckEdit.removeQuestionDialog;
    final deckName = controller.draftName.trim().isNotEmpty
        ? controller.draftName.trim()
        : (controller.deck?.name ?? '');

    final choice = await ConfirmationDialog.show(
      context,
      title: copy.title,
      message: copy.message(name: deckName),
      confirmLabel: copy.confirm,
      cancelLabel: t.common.actions.cancel,
      tone: ConfirmTone.destructive,
    );

    if (choice != ConfirmChoice.confirm || !context.mounted) {
      return;
    }

    controller.removeQuestion(question.id);
    Navigator.of(context).pop();
  }

  Future<void> _handleEditQuestion(BuildContext context) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    await LearnQuestionEditRouteData(questionId: question.id)
        .push<void>(navigator.context);
    await controller.reloadQuestion(question.id);
  }
}
