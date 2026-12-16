import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/ui/question_edit/question_options_editor.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

class QuestionEditScreen extends StatelessWidget {
  const QuestionEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isCreating = context.select<QuestionEditController, bool>(
      (c) => c.isCreating,
    );
    final isLoading = context.select<QuestionEditController, bool>(
      (c) => c.isLoading,
    );
    final isSaving = context.select<QuestionEditController, bool>(
      (c) => c.isSaving,
    );
    final canSave = context.select<QuestionEditController, bool>(
      (c) => c.canSave,
    );

    final copy = t.learn.questionEdit;

    return Scaffold(
      appBar: AppBar(
        title: Text(isCreating ? copy.createTitle : copy.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              onPressed: canSave ? () => unawaited(_handleSave(context)) : null,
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
          : const _QuestionEditForm(),
    );
  }

  Future<void> _handleSave(BuildContext context) async {
    final controller = context.read<QuestionEditController>();

    if (!controller.canSave) return;

    final copy = t.learn.questionEdit;

    final choice = await ConfirmationDialog.show(
      context,
      title: controller.isCreating
          ? copy.createSaveDialog.title
          : copy.saveDialog.title,
      message: controller.isCreating
          ? copy.createSaveDialog.message
          : copy.saveDialog.message,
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
}

class _QuestionEditForm extends StatefulWidget {
  const _QuestionEditForm();

  @override
  State<_QuestionEditForm> createState() => _QuestionEditFormState();
}

class _QuestionEditFormState extends State<_QuestionEditForm> {
  late final TextEditingController _promptController;
  late final TextEditingController _newCategoryController;

  @override
  void initState() {
    super.initState();
    final controller = context.read<QuestionEditController>();
    _promptController = TextEditingController(text: controller.prompt);
    _newCategoryController = TextEditingController(
      text: controller.newCategoryName,
    );
  }

  @override
  void dispose() {
    _promptController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = t.learn.questionEdit;
    final isCreating = context.select<QuestionEditController, bool>(
      (c) => c.isCreating,
    );
    final categories = context
        .select<QuestionEditController, List<QuizCategory>>(
          (c) => c.categories,
        );
    final selectedCategoryId = context.select<QuestionEditController, String?>(
      (c) => c.categoryId,
    );
    final isCreatingNewCategory = context.select<QuestionEditController, bool>(
      (c) => c.isCreatingNewCategory,
    );
    final difficulty = context
        .select<QuestionEditController, QuestionDifficulty>(
          (c) => c.difficulty,
        );
    final kind = context.select<QuestionEditController, QuestionKind>(
      (c) => c.kind,
    );

    final validCategoryId =
        selectedCategoryId != null &&
            categories.any((c) => c.id == selectedCategoryId)
        ? selectedCategoryId
        : null;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(copy.promptLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _promptController,
                  minLines: 2,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: copy.promptHint,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: context
                      .read<QuestionEditController>()
                      .updatePrompt,
                ),
                const SizedBox(height: 24),
                Text(copy.categoryLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment<bool>(
                      value: false,
                      enabled: categories.isNotEmpty,
                      label: Text(copy.existingCategoryMode),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      label: Text(copy.newCategoryMode),
                    ),
                  ],
                  selected: {isCreatingNewCategory},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      context.read<QuestionEditController>().setCategoryMode(
                        isNew: selection.first,
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                if (isCreatingNewCategory)
                  TextFormField(
                    controller: _newCategoryController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: copy.newCategoryHint,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: context
                        .read<QuestionEditController>()
                        .updateNewCategoryName,
                  )
                else
                  DropdownButtonFormField<String?>(
                    initialValue: validCategoryId,
                    hint: Text(copy.selectCategoryHint),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      if (!isCreating && validCategoryId == null)
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(copy.uncategorized),
                        ),
                      for (final category in categories)
                        DropdownMenuItem<String?>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: context
                        .read<QuestionEditController>()
                        .updateCategory,
                  ),
                const SizedBox(height: 24),
                Text(copy.difficultyLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<QuestionDifficulty>(
                  segments: [
                    for (final diff in const [
                      QuestionDifficulty.easy,
                      QuestionDifficulty.medium,
                      QuestionDifficulty.hard,
                    ])
                      ButtonSegment<QuestionDifficulty>(
                        value: diff,
                        label: Text(diff.localizedLabel),
                      ),
                  ],
                  selected: {difficulty},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      context.read<QuestionEditController>().updateDifficulty(
                        selection.first,
                      );
                    }
                  },
                ),
                const SizedBox(height: 24),
                Text(copy.kindLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<QuestionKind>(
                  segments: [
                    ButtonSegment<QuestionKind>(
                      value: QuestionKind.multipleChoice,
                      label: Text(t.learn.generate.kinds.multipleChoice),
                    ),
                    ButtonSegment<QuestionKind>(
                      value: QuestionKind.trueFalse,
                      label: Text(t.learn.generate.kinds.trueFalse),
                    ),
                  ],
                  selected: {kind},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      context.read<QuestionEditController>().updateKind(
                        selection.first,
                      );
                    }
                  },
                ),
                const SizedBox(height: 24),
                const QuestionOptionsEditor(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
