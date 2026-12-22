import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

import 'question_option_rows.dart';

/// Sliver-based editor for question answer options.
/// Must be mounted inside a sliver context (e.g., [CustomScrollView] or
/// [SliverMainAxisGroup]).
class QuestionOptionsEditor extends StatefulWidget {
  const QuestionOptionsEditor({super.key});

  @override
  State<QuestionOptionsEditor> createState() => _QuestionOptionsEditorState();
}

class _QuestionOptionsEditorState extends State<QuestionOptionsEditor> {
  final GlobalKey _addButtonKey = GlobalKey();
  bool? _previousCanAddOption;

  void _scrollToAddButton() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final buttonContext = _addButtonKey.currentContext;
      if (buttonContext != null && buttonContext.mounted) {
        unawaited(
          Scrollable.ensureVisible(
            buttonContext,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.learn.questionEdit;
    final options = context
        .select<QuestionEditController, List<EditableQuestionOption>>(
          (c) => c.options,
        );
    final kind = context.select<QuestionEditController, QuestionKind>(
      (c) => c.kind,
    );
    final canAddOption = context.select<QuestionEditController, bool>(
      (c) => c.canAddOption,
    );
    final canRemoveOption = context.select<QuestionEditController, bool>(
      (c) => c.canRemoveOption,
    );
    final canReorderBlanks = context.select<QuestionEditController, bool>(
      (c) => c.canReorderBlanks,
    );

    if (_previousCanAddOption == false && canAddOption) {
      _scrollToAddButton();
    }
    _previousCanAddOption = canAddOption;

    final controller = context.read<QuestionEditController>();

    final (title, subtitle) = switch (kind) {
      QuestionKind.multipleChoice => (
        copy.optionsLabel,
        copy.multipleChoiceHint,
      ),
      QuestionKind.trueFalse => (copy.optionsLabel, copy.trueFalseHint),
      QuestionKind.identification => (
        copy.identificationAnswerLabel,
        copy.identificationHint,
      ),
      QuestionKind.fillInTheBlank => (
        copy.blanksLabel,
        copy.fillInTheBlankHint,
      ),
    };

    final itemCount = kind == QuestionKind.identification
        ? (options.isEmpty ? 0 : 1)
        : options.length;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _OptionsHeader(title: title, subtitle: subtitle),
          ),
        ),
        if (kind == QuestionKind.fillInTheBlank)
          SliverReorderableList(
            itemCount: options.length,
            onReorder: controller.reorderBlank,
            proxyDecorator: (child, index, animation) =>
                Material(type: MaterialType.transparency, child: child),
            itemBuilder: (context, index) => _buildBlankItem(
              context,
              option: options[index],
              index: index,
              isLast: index == options.length - 1,
              canDelete: canRemoveOption,
              canReorder: canReorderBlanks,
              controller: controller,
            ),
          )
        else
          SliverList.separated(
            itemCount: itemCount,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final option = options[index];
              return switch (kind) {
                QuestionKind.trueFalse => TrueFalseOptionRow(
                  key: ValueKey(option.keyId),
                  label: option.label,
                  isCorrect: option.isCorrect,
                  onSelectCorrect: () => controller.selectCorrectOption(index),
                ),
                QuestionKind.multipleChoice => MultipleChoiceOptionRow(
                  key: ValueKey(option.keyId),
                  label: option.label,
                  isCorrect: option.isCorrect,
                  hintText: copy.optionHint(n: index + 1),
                  canDelete: canRemoveOption,
                  removeTooltip: copy.removeOptionTooltip,
                  onSelectCorrect: () => controller.selectCorrectOption(index),
                  onLabelChanged: (value) =>
                      controller.updateOptionLabel(index, value),
                  onRemove: () => controller.removeOption(index),
                ),
                QuestionKind.identification => IdentificationAnswerRow(
                  key: ValueKey(option.keyId),
                  label: option.label,
                  hintText: copy.identificationAnswerHint,
                  onLabelChanged: (value) =>
                      controller.updateOptionLabel(index, value),
                ),
                QuestionKind.fillInTheBlank => const SizedBox.shrink(),
              };
            },
          ),
        if (canAddOption)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: OutlinedButton.icon(
                key: _addButtonKey,
                onPressed: controller.addOption,
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  kind == QuestionKind.fillInTheBlank
                      ? copy.addBlank
                      : copy.addOption,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBlankItem(
    BuildContext context, {
    required EditableQuestionOption option,
    required int index,
    required bool isLast,
    required bool canDelete,
    required bool canReorder,
    required QuestionEditController controller,
  }) {
    final copy = t.learn.questionEdit;

    return Padding(
      key: ValueKey(option.keyId),
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (canReorder)
            ReorderableDragStartListener(
              key: ValueKey('drag_${option.keyId}'),
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: SizedBox(
                  width: 28,
                  height: 48,
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          Expanded(
            key: ValueKey('content_${option.keyId}'),
            child: FillInTheBlankOptionRow(
              index: index,
              blankLabel: option.blankLabel,
              label: option.label,
              blankLabelHintText: copy.blankLabelHint(n: index + 1),
              answerHintText: copy.blankAnswerHint(n: index + 1),
              canDelete: canDelete,
              removeTooltip: copy.removeOptionTooltip,
              onBlankLabelChanged: (value) =>
                  controller.updateOptionBlankLabel(index, value),
              onLabelChanged: (value) =>
                  controller.updateOptionLabel(index, value),
              onRemove: () => controller.removeOption(index),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionsHeader extends StatelessWidget {
  const _OptionsHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(subtitle, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
