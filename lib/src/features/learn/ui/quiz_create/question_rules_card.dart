import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/question_constraints.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

/// Collapsible list of the rules an imported question must follow, so a
/// hand-written JSON file can be fixed before the preview complains.
class QuestionRulesCard extends StatelessWidget {
  const QuestionRulesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = t.learn.create.rules;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final rules = [
      strings.prompt,
      strings.correctOption(n: QuestionConstraints.correctOptionCount),
      strings.trueFalse(n: QuestionConstraints.trueFalseOptionCount),
      strings.multipleChoice(
        n: QuestionConstraints.minMultipleChoiceOptionCount,
      ),
      strings.optionLabels,
    ];

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLow,
      child: ExpansionTile(
        leading: const Icon(Icons.rule_outlined),
        title: Text(strings.title, style: textTheme.titleSmall),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppPadding.all,
          0,
          AppPadding.all,
          AppSpacing.sm,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final rule in rules)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(rule, style: textTheme.bodySmall)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
