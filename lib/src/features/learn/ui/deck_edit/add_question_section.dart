import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/add_question_flow/add_deck_question_flow.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class AddQuestionSection extends StatelessWidget {
  const AddQuestionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final questionCount = context.select<DeckEditController, int>(
      (c) => c.deckQuestions.length,
    );
    final hasAvailable = context.select<DeckEditController, bool>(
      (c) => c.hasAvailableQuestionsToAdd,
    );
    final copy = t.learn.deckEdit.questionsSection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          copy.title(count: questionCount),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: hasAvailable
              ? () => unawaited(_startAddFlow(context))
              : null,
          icon: const Icon(Icons.add_rounded),
          label: Text(copy.addQuestion),
        ),
        if (!hasAvailable) ...[
          const SizedBox(height: 8),
          Text(
            copy.allQuestionsAdded,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  Future<void> _startAddFlow(BuildContext context) async {
    final controller = context.read<DeckEditController>();
    final selected = await AddDeckQuestionFlow.run(
      context,
      controller: controller,
    );
    if (selected != null) {
      controller.addQuestion(selected);
    }
  }
}
