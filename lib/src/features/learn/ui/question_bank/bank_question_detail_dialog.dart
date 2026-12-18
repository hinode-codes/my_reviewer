import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/minimum_deck_block_dialog.dart';
import 'package:my_reviewer/src/features/learn/ui/question_bank/remove_from_decks_sheet.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/question_detail_dialog_shell.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

class BankQuestionDetailDialog extends StatefulWidget {
  const BankQuestionDetailDialog({
    super.key,
    required this.question,
    required this.categoryName,
    required this.controller,
  });

  final QuizQuestion question;
  final String categoryName;
  final QuestionBankController controller;

  static Future<void> show(
    BuildContext context, {
    required QuizQuestion question,
    required String categoryName,
  }) {
    final controller = context.read<QuestionBankController>();
    return showDialog<void>(
      context: context,
      builder: (_) => BankQuestionDetailDialog(
        question: question,
        categoryName: categoryName,
        controller: controller,
      ),
    );
  }

  @override
  State<BankQuestionDetailDialog> createState() =>
      _BankQuestionDetailDialogState();
}

class _BankQuestionDetailDialogState extends State<BankQuestionDetailDialog> {
  late List<({QuizDeck deck, int questionCount})> _latestOwningDecks = const [];
  late Future<List<QuizDeck>> _owningDecksFuture;

  @override
  void initState() {
    super.initState();
    _owningDecksFuture = _loadOwningDecks();
  }

  Future<List<QuizDeck>> _loadOwningDecks() async {
    final items = await widget.controller.getOwningDecksWithCounts(
      widget.question.id,
    );
    _latestOwningDecks = items;
    return [for (final item in items) item.deck];
  }

  void _refreshOwningDecks() {
    setState(() {
      _owningDecksFuture = _loadOwningDecks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bankCopy = t.learn.questionBank.dialog;

    return QuestionDetailDialogShell(
      question: widget.question,
      categoryName: widget.categoryName,
      owningDecksFuture: _owningDecksFuture,
      headerActions: [
        IconButton(
          tooltip: bankCopy.editQuestionTooltip,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => unawaited(_handleEditQuestion(context)),
        ),
        IconButton(
          tooltip: bankCopy.deleteQuestionTooltip,
          icon: const Icon(Icons.delete_outline_outlined),
          onPressed: () => unawaited(_handleDeleteQuestion(context)),
          color: Theme.of(context).colorScheme.error,
        ),
      ],
      ownedDecksFooter: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: OutlinedButton.icon(
          onPressed: () => unawaited(_handleRemoveFromDecks(context)),
          icon: const Icon(Icons.playlist_remove_rounded),
          label: Text(bankCopy.removeFromDecks),
        ),
      ),
    );
  }

  Future<void> _handleDeleteQuestion(BuildContext context) async {
    final violations = await widget.controller.findMinimumDeckViolations([
      widget.question.id,
    ]);
    if (!context.mounted) return;

    if (violations.isNotEmpty) {
      await MinimumDeckBlockDialog.show(context, violations: violations);
      return;
    }

    final copy = t.learn.questionBank.deleteDialog;
    final choice = await ConfirmationDialog.show(
      context,
      title: copy.title,
      message: copy.message,
      confirmLabel: copy.confirm,
      cancelLabel: t.common.actions.cancel,
      tone: ConfirmTone.destructive,
    );

    if (choice != ConfirmChoice.confirm || !context.mounted) {
      return;
    }

    await widget.controller.deleteQuestion(widget.question.id);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleEditQuestion(BuildContext context) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    await LearnQuestionEditRouteData(questionId: widget.question.id)
        .push<void>(navigator.context);
    await widget.controller.reload();
  }

  Future<void> _handleRemoveFromDecks(BuildContext context) async {
    final selectedDeckIds = await RemoveFromDecksSheet.show(
      context,
      owningDecks: _latestOwningDecks,
    );

    if (selectedDeckIds == null || selectedDeckIds.isEmpty || !mounted) {
      return;
    }

    await widget.controller.removeQuestionFromDecks(
      questionId: widget.question.id,
      deckIds: selectedDeckIds,
    );
    _refreshOwningDecks();
  }
}
