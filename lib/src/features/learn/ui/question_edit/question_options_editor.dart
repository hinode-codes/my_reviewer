import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_edit_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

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
    final theme = Theme.of(context);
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(copy.optionsLabel, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(copy.trueFalseHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          if (isTrueFalse)
            _TrueFalseOptionRow(
              key: ValueKey(options[i].keyId),
              index: i,
              option: options[i],
            )
          else
            _MultipleChoiceOptionRow(
              key: ValueKey(options[i].keyId),
              index: i,
              option: options[i],
              canDelete: options.length > 2,
            ),
        ],
        if (!isTrueFalse) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: _addChoiceButtonKey,
            onPressed: context.read<QuestionEditController>().addOption,
            icon: const Icon(Icons.add_rounded),
            label: Text(copy.addOption),
          ),
        ],
      ],
    );
  }
}

class _TrueFalseOptionRow extends StatelessWidget {
  const _TrueFalseOptionRow({
    super.key,
    required this.index,
    required this.option,
  });

  final int index;
  final EditableQuestionOption option;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCorrect = option.isCorrect;

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            context.read<QuestionEditController>().selectCorrectOption(index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            children: [
              Icon(
                isCorrect
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: isCorrect ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MultipleChoiceOptionRow extends StatefulWidget {
  const _MultipleChoiceOptionRow({
    super.key,
    required this.index,
    required this.option,
    required this.canDelete,
  });

  final int index;
  final EditableQuestionOption option;
  final bool canDelete;

  @override
  State<_MultipleChoiceOptionRow> createState() =>
      _MultipleChoiceOptionRowState();
}

class _MultipleChoiceOptionRowState extends State<_MultipleChoiceOptionRow> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.option.label);
  }

  @override
  void didUpdateWidget(covariant _MultipleChoiceOptionRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.option.label != widget.option.label &&
        _textController.text != widget.option.label) {
      _textController.text = widget.option.label;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.learn.questionEdit;
    final isCorrect = widget.option.isCorrect;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () => context
              .read<QuestionEditController>()
              .selectCorrectOption(widget.index),
          icon: Icon(
            isCorrect
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: _textController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: copy.optionHint(n: widget.index + 1),
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) => context
                .read<QuestionEditController>()
                .updateOptionLabel(widget.index, value),
          ),
        ),
        if (widget.canDelete) ...[
          const SizedBox(width: 8),
          IconButton(
            tooltip: copy.removeOptionTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context
                .read<QuestionEditController>()
                .removeOption(widget.index),
          ),
        ],
      ],
    );
  }
}
