import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_creation_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_existing_questions_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_action_state.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/existing_questions_picker_body.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/quiz_create_action_bar.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Select-existing flow: tick questions from the bank, then save the deck.
class QuizCreateExistingScreen extends StatelessWidget {
  const QuizCreateExistingScreen({super.key, required this.onFinished});

  /// Called with the snackbar message once the deck was saved.
  final ValueChanged<String> onFinished;
  @override
  Widget build(BuildContext context) {
    final canContinue = context.select<QuizExistingQuestionsController, bool>(
      (c) => c.canContinue,
    );
    final isSaving = context.select<QuizExistingQuestionsController, bool>(
      (c) => c.isSavingManualDeck,
    );
    final selected = context.select<QuizExistingQuestionsController, int>(
      (c) => c.selectedQuestionCount,
    );
    final isAppending = context.select<QuizCreationSessionController, bool>(
      (c) => c.isAppending,
    );
    final actions = t.learn.sourcePicker.actions;
    final strings = t.learn.create.selectExisting;
    final theme = Theme.of(context);

    final label = isAppending
        ? (selected > 0
              ? actions.addQuestionsWithCount(n: selected)
              : actions.addQuestions)
        : (selected > 0
              ? actions.createDeckWithCount(n: selected)
              : actions.createDeck);

    return Scaffold(
      appBar: AppBar(
        title: Text(isAppending ? strings.appendTitle : strings.title),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppPadding.all,
              AppPadding.all,
              AppPadding.all,
              AppSpacing.xs,
            ),
            child: Text(
              isAppending ? strings.appendSubtitle : strings.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Expanded(child: ExistingQuestionsPickerBody()),
        ],
      ),
      bottomNavigationBar: QuizCreateActionBar(
        label: label,
        state: isSaving
            ? QuizCreateActionState.busy
            : canContinue
            ? QuizCreateActionState.enabled
            : QuizCreateActionState.disabled,
        onPressed: () => _save(context),
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final controller = context.read<QuizExistingQuestionsController>();
    final deckName = context.read<QuizCreationSessionController>().deckName;

    final result = await controller.save(deckName: deckName);
    if (result == null || !context.mounted) return;

    final strings = t.learn.sourcePicker.existingSection;
    onFinished(
      result.createdNewDeck
          ? strings.createdDeck(n: result.questionCount)
          : strings.addedQuestions(n: result.questionCount),
    );
  }
}
