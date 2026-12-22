import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

class ManageCategoriesSheet extends StatefulWidget {
  const ManageCategoriesSheet({super.key, required this.controller});

  final QuestionBankController controller;

  static Future<void> show(BuildContext context) {
    final controller = context.read<QuestionBankController>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ManageCategoriesSheet(controller: controller),
    );
  }

  @override
  State<ManageCategoriesSheet> createState() => _ManageCategoriesSheetState();
}

class _ManageCategoriesSheetState extends State<ManageCategoriesSheet> {
  bool _isBusy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Manage categories',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: t.common.actions.close,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            if (_isBusy)
              const LinearProgressIndicator(minHeight: 2)
            else
              const Divider(height: 1),
            Flexible(
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) {
                  final categories = widget.controller.categories;
                  if (categories.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No categories yet.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: categories.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final count = widget.controller.questionCountForCategory(
                        category.id,
                      );

                      return ListTile(
                        leading: const Icon(Icons.label_outline_rounded),
                        title: Text(category.name),
                        subtitle: Text(_questionCountLabel(count)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Rename category',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: _isBusy
                                  ? null
                                  : () => unawaited(_handleRename(category)),
                            ),
                            IconButton(
                              tooltip: 'Delete category',
                              icon: const Icon(Icons.delete_outline_outlined),
                              color: theme.colorScheme.error,
                              onPressed: _isBusy
                                  ? null
                                  : () => unawaited(_handleDelete(category)),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleRename(QuizCategory category) async {
    final otherCategories = [
      for (final c in widget.controller.categories)
        if (c.id != category.id) c,
    ];

    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _RenameCategoryDialog(
        initialName: category.name,
        otherCategories: otherCategories,
      ),
    );
    if (newName == null || !mounted) return;

    await _runGuarded(() async {
      final result = await widget.controller.renameCategory(
        categoryId: category.id,
        newName: newName,
      );
      if (!mounted) return;

      switch (result) {
        case CategoryRenameSucceeded():
        case CategoryRenameUnchanged():
          return;
        case CategoryRenameConflict(:final existing):
          await _confirmAndMerge(source: category, target: existing);
      }
    });
  }

  Future<void> _confirmAndMerge({
    required QuizCategory source,
    required QuizCategory target,
  }) async {
    final sourceCount = widget.controller.questionCountForCategory(source.id);
    final moveText = sourceCount == 0
        ? '"${source.name}" has no questions and will be removed.'
        : sourceCount == 1
        ? '1 question will be moved to "${target.name}" and "${source.name}" will be removed.'
        : '$sourceCount questions will be moved to "${target.name}" and "${source.name}" will be removed.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Merge categories?'),
        content: Text(
          'A category named "${target.name}" already exists. '
          'Merge "${source.name}" into "${target.name}"?\n\n$moveText',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t.common.actions.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Merge'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await widget.controller.mergeCategories(
      sourceCategoryId: source.id,
      targetCategoryId: target.id,
    );
  }

  Future<void> _handleDelete(QuizCategory category) async {
    final count = widget.controller.questionCountForCategory(category.id);
    final message = count == 0
        ? 'Remove the empty category "${category.name}"?'
        : count == 1
        ? '1 question in "${category.name}" will be moved to Uncategorized and kept.'
        : '$count questions in "${category.name}" will be moved to Uncategorized and kept.';

    final choice = await ConfirmationDialog.show(
      context,
      title: 'Delete category?',
      message: message,
      confirmLabel: 'Delete',
      cancelLabel: t.common.actions.cancel,
      tone: ConfirmTone.destructive,
    );
    if (choice != ConfirmChoice.confirm || !mounted) return;

    await _runGuarded(() => widget.controller.deleteCategory(category.id));
  }

  Future<void> _runGuarded(Future<void> Function() action) async {
    setState(() => _isBusy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Action failed: $error')));
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  String _questionCountLabel(int count) => switch (count) {
    0 => 'No questions',
    1 => '1 question',
    _ => '$count questions',
  };
}

class _RenameCategoryDialog extends StatefulWidget {
  const _RenameCategoryDialog({
    required this.initialName,
    required this.otherCategories,
  });

  final String initialName;
  final List<QuizCategory> otherCategories;

  @override
  State<_RenameCategoryDialog> createState() => _RenameCategoryDialogState();
}

class _RenameCategoryDialogState extends State<_RenameCategoryDialog> {
  late final TextEditingController _textController;
  bool _hasEdited = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialName)
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.initialName.length,
      );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  QuizCategory? _findConflict(String trimmed) {
    if (trimmed.isEmpty || trimmed == widget.initialName) return null;
    final lower = trimmed.toLowerCase();
    for (final c in widget.otherCategories) {
      if (c.name.trim().toLowerCase() == lower) {
        return c;
      }
    }
    return null;
  }

  void _submit() {
    final trimmed = _textController.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _hasEdited = true);
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _textController.text.trim();
    final isEmpty = trimmed.isEmpty;
    final conflict = _findConflict(trimmed);

    return AlertDialog(
      title: const Text('Rename category'),
      content: TextField(
        controller: _textController,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() => _hasEdited = true),
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Category name',
          errorText: _hasEdited && isEmpty ? 'Enter a category name.' : null,
          helperText: conflict != null
              ? 'Matches "${conflict.name}". You\'ll be asked to merge.'
              : null,
          helperMaxLines: 2,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.common.actions.cancel),
        ),
        FilledButton(
          onPressed: isEmpty ? null : _submit,
          child: Text(conflict != null ? 'Merge...' : 'Save'),
        ),
      ],
    );
  }
}
