import 'package:material_ui/material_ui.dart';

import 'inline_math_text_field.dart';

class TrueFalseOptionRow extends StatelessWidget {
  const TrueFalseOptionRow({
    super.key,
    required this.label,
    required this.isCorrect,
    required this.onSelectCorrect,
  });

  final String label;
  final bool isCorrect;
  final VoidCallback onSelectCorrect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSelectCorrect,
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
                  label,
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

class MultipleChoiceOptionRow extends StatelessWidget {
  const MultipleChoiceOptionRow({
    super.key,
    required this.label,
    required this.isCorrect,
    required this.hintText,
    required this.canDelete,
    required this.removeTooltip,
    required this.onSelectCorrect,
    required this.onLabelChanged,
    required this.onRemove,
  });

  final String label;
  final bool isCorrect;
  final String hintText;
  final bool canDelete;
  final String removeTooltip;
  final VoidCallback onSelectCorrect;
  final ValueChanged<String> onLabelChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onSelectCorrect,
          icon: Icon(
            isCorrect
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InlineMathTextField(
            value: label,
            hintText: hintText,
            wrapBareNumbers: true,
            onChanged: onLabelChanged,
          ),
        ),
        if (canDelete) ...[
          const SizedBox(width: 8),
          IconButton(
            tooltip: removeTooltip,
            icon: const Icon(Icons.close_rounded),
            onPressed: onRemove,
          ),
        ],
      ],
    );
  }
}

class IdentificationAnswerRow extends StatelessWidget {
  const IdentificationAnswerRow({
    super.key,
    required this.label,
    required this.hintText,
    required this.onLabelChanged,
  });

  final String label;
  final String hintText;
  final ValueChanged<String> onLabelChanged;

  @override
  Widget build(BuildContext context) {
    return InlineMathTextField(
      value: label,
      hintText: hintText,
      onChanged: onLabelChanged,
    );
  }
}

class FillInTheBlankOptionRow extends StatelessWidget {
  const FillInTheBlankOptionRow({
    super.key,
    required this.index,
    required this.blankLabel,
    required this.label,
    required this.blankLabelHintText,
    required this.answerHintText,
    required this.canDelete,
    required this.removeTooltip,
    required this.onBlankLabelChanged,
    required this.onLabelChanged,
    required this.onRemove,
  });

  final int index;
  final String blankLabel;
  final String label;
  final String blankLabelHintText;
  final String answerHintText;
  final bool canDelete;
  final String removeTooltip;
  final ValueChanged<String> onBlankLabelChanged;
  final ValueChanged<String> onLabelChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#${index + 1}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: blankLabel,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: blankLabelHintText,
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: onBlankLabelChanged,
                  ),
                ),
                if (canDelete) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: removeTooltip,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: onRemove,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            InlineMathTextField(
              value: label,
              hintText: answerHintText,
              onChanged: onLabelChanged,
            ),
          ],
        ),
      ),
    );
  }
}
