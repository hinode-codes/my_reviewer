import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_edit_controller.dart';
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
  final GlobalKey _addChoiceButtonKey = GlobalKey();
  bool? _previousIsTrueFalse;

  void _scrollToAddChoiceButton() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final buttonContext = _addChoiceButtonKey.currentContext;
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
    final isTrueFalse = context.select<QuestionEditController, bool>(
      (c) => c.isTrueFalse,
    );

    if (_previousIsTrueFalse == true && !isTrueFalse) {
      _scrollToAddChoiceButton();
    }
    _previousIsTrueFalse = isTrueFalse;

    final controller = context.read<QuestionEditController>();

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _OptionsHeader(
              title: copy.optionsLabel,
              subtitle: copy.trueFalseHint,
            ),
          ),
        ),
        SliverList.separated(
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final option = options[index];
            if (isTrueFalse) {
              return TrueFalseOptionRow(
                key: ValueKey(option.keyId),
                label: option.label,
                isCorrect: option.isCorrect,
                onSelectCorrect: () => controller.selectCorrectOption(index),
              );
            }
            return MultipleChoiceOptionRow(
              key: ValueKey(option.keyId),
              label: option.label,
              isCorrect: option.isCorrect,
              hintText: copy.optionHint(n: index + 1),
              canDelete: options.length > 2,
              removeTooltip: copy.removeOptionTooltip,
              onSelectCorrect: () => controller.selectCorrectOption(index),
              onLabelChanged: (value) =>
                  controller.updateOptionLabel(index, value),
              onRemove: () => controller.removeOption(index),
            );
          },
        ),
        if (!isTrueFalse)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: OutlinedButton.icon(
                key: _addChoiceButtonKey,
                onPressed: controller.addOption,
                icon: const Icon(Icons.add_rounded),
                label: Text(copy.addOption),
              ),
            ),
          ),
      ],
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
