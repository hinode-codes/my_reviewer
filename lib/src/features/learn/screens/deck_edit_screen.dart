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

class DeckEditScreen extends StatefulWidget {
  const DeckEditScreen({super.key});

  @override
  State<DeckEditScreen> createState() => _DeckEditScreenState();
}

class _DeckEditScreenState extends State<DeckEditScreen> {
  bool _isConfirmingLeave = false;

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
    final canUndo = context.select<DeckEditController, bool>((c) => c.canUndo);
    final canRedo = context.select<DeckEditController, bool>((c) => c.canRedo);
    final controller = context.read<DeckEditController>();

    return PopScope(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_handleLeaveAttempt());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.learn.deckEdit.title),
          actions: [
            IconButton(
              tooltip: t.common.actions.undo,
              icon: const Icon(Icons.undo_rounded),
              onPressed: canUndo ? controller.undo : null,
            ),
            IconButton(
              tooltip: t.common.actions.redo,
              icon: const Icon(Icons.redo_rounded),
              onPressed: canRedo ? controller.redo : null,
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(
                onPressed: canSave ? () => unawaited(_handleSave()) : null,
                child: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Row(
                        children: [
                          const Icon(Icons.save_outlined),
                          const SizedBox(width: 8),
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

  Future<void> _handleSave() async {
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

    if (choice != ConfirmChoice.confirm || !mounted) {
      return;
    }

    final saved = await controller.save();
    if (saved && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _handleLeaveAttempt() async {
    final controller = context.read<DeckEditController>();
    if (_isConfirmingLeave || controller.isSaving) return;

    _isConfirmingLeave = true;
    try {
      final choice = await ConfirmationDialog.show(
        context,
        title: t.learn.deckEdit.leaveDialog.title,
        message: t.learn.deckEdit.leaveDialog.message,
        confirmLabel: t.learn.deckEdit.leaveDialog.confirm,
        cancelLabel: t.common.actions.cancel,
        tone: ConfirmTone.destructive,
      );

      if (choice != ConfirmChoice.confirm || !mounted) {
        return;
      }

      Navigator.of(context).pop(false);
    } finally {
      _isConfirmingLeave = false;
    }
  }
}
