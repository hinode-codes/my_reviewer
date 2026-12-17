import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_creation_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_json_import_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_action_state.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/json_import_body.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/quiz_create_action_bar.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Import flow: pick or paste JSON, preview it, import it.
class QuizCreateImportScreen extends StatelessWidget {
  const QuizCreateImportScreen({super.key, required this.onFinished});

  /// Called with the snackbar message once the import succeeded.
  final ValueChanged<String> onFinished;

  @override
  Widget build(BuildContext context) {
    final canContinue = context.select<QuizJsonImportController, bool>(
      (c) => c.canContinue,
    );
    final isImporting = context.select<QuizJsonImportController, bool>(
      (c) => c.isImporting,
    );
    final strings = t.learn.create.importJson;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(strings.title)),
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
              strings.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Expanded(child: JsonImportBody()),
        ],
      ),
      bottomNavigationBar: QuizCreateActionBar(
        label: t.learn.sourcePicker.actions.importDeck,
        state: isImporting
            ? QuizCreateActionState.busy
            : canContinue
            ? QuizCreateActionState.enabled
            : QuizCreateActionState.disabled,
        onPressed: () => _import(context),
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final controller = context.read<QuizJsonImportController>();
    final deckName = context.read<QuizCreationSessionController>().deckName;

    final summary = await controller.importJson(deckName: deckName);
    if (summary == null || !context.mounted) return;

    onFinished(_messageFor(summary));
  }

  String _messageFor(QuizImportSummary summary) {
    final strings = t.learn.sourcePicker.importSection;
    final totalQuestions =
        summary.questionsCreated + summary.questionsDeduplicated;
    return summary.decksCreated > 0
        ? strings.importedDecks(
            n: summary.decksCreated,
            questions: totalQuestions,
          )
        : strings.importedQuestions(n: totalQuestions);
  }
}
