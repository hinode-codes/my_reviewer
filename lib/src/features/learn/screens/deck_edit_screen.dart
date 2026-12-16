import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/add_question_section.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/deck_rename_section.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/sliver_categorized_questions.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

class DeckEditScreen extends StatelessWidget {
  const DeckEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<DeckEditController, bool>(
      (c) => c.isLoading,
    );
    final isSaving = context.select<DeckEditController, bool>(
      (c) => c.isSaving,
    );
    final canLeave = context.select<DeckEditController, bool>(
      (c) => c.canLeave,
    );
    final canSave = context.select<DeckEditController, bool>((c) => c.canSave);

    return PopScope(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _showMinimumRequiredSnackBar(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.learn.deckEdit.title),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(
                onPressed: canSave
                    ? () => unawaited(_handleSave(context))
                    : null,
                child: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Row(
                        children: [
                          Icon(Icons.save_outlined),
                          SizedBox(width: 8),
                          Text(t.common.actions.save),
                        ],
                      ),
              ),
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : const CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                    sliver: SliverToBoxAdapter(child: DeckRenameSection()),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 24)),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(child: AddQuestionSection()),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 24)),
                  SliverCategorizedQuestions(),
                  SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
      ),
    );
  }

  Future<void> _handleSave(BuildContext context) async {
    final controller = context.read<DeckEditController>();
    if (!controller.canSave) return;

    final choice = await ConfirmationDialog.show(
      context,
      title: t.learn.deckEdit.saveDialog.title,
      message: t.learn.deckEdit.saveDialog.message(
        name: controller.draftName.trim(),
      ),
      confirmLabel: t.common.actions.save,
      cancelLabel: t.common.actions.cancel,
    );

    if (choice != ConfirmChoice.confirm || !context.mounted) {
      return;
    }

    final saved = await controller.save();
    if (saved && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _showMinimumRequiredSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            t.learn.deckEdit.validation.minimumRequired(
              n: DeckEditController.minQuestionsRequired,
            ),
          ),
        ),
      );
  }
}
