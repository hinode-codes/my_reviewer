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
