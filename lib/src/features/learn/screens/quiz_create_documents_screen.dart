import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_creation_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_document_source_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_action_state.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/documents_group_list.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/quiz_create_action_bar.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Generate flow, step 1 of 2: choose scanned pages or whole groups.
class QuizCreateDocumentsScreen extends StatelessWidget {
  const QuizCreateDocumentsScreen({super.key, required this.onContinue});

  final ValueChanged<QuizGenerationSource> onContinue;

  @override
  Widget build(BuildContext context) {
    final canContinue = context.select<QuizDocumentSourceController, bool>(
      (c) => c.canContinue,
    );
    final selectedPages = context.select<QuizDocumentSourceController, int>(
      (c) => c.selectedPageCount,
    );
    final isAppending = context.select<QuizCreationSessionController, bool>(
      (c) => c.isAppending,
    );
    final actions = t.learn.sourcePicker.actions;
    final strings = t.learn.create.documents;
    final theme = Theme.of(context);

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
              isAppending
                  ? t.learn.sourcePicker.appendDisclaimer
                  : strings.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Expanded(child: DocumentGroupsList()),
        ],
      ),
      bottomNavigationBar: QuizCreateActionBar(
        label: selectedPages > 0
            ? actions.continueWithPages(n: selectedPages)
            : actions.continueNext,
        state: canContinue
            ? QuizCreateActionState.enabled
            : QuizCreateActionState.disabled,
        onPressed: () {
          final source = context
              .read<QuizDocumentSourceController>()
              .buildSource();
          if (source != null) onContinue(source);
        },
      ),
    );
  }
}
