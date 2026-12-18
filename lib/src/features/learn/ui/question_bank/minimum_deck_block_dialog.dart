import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class MinimumDeckBlockDialog extends StatelessWidget {
  const MinimumDeckBlockDialog({super.key, required this.violations});

  final List<DeckDeletionConstraint> violations;

  static Future<void> show(
    BuildContext context, {
    required List<DeckDeletionConstraint> violations,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => MinimumDeckBlockDialog(violations: violations),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.learn.questionBank.minQuestionsDialog;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      title: Text(copy.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 320),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(copy.message(min: DeckEditController.minQuestionsRequired)),
              const SizedBox(height: AppSpacing.md),
              for (final (index, v) in violations.indexed) ...[
                if (index > 0) const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.deck.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        copy.deckBreakdown(
                          current: v.currentCount,
                          removing: v.selectedCount,
                          remaining: v.remainingCount < 0
                              ? 0
                              : v.remainingCount,
                          min: v.minRequired,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.common.actions.close),
        ),
      ],
    );
  }
}
