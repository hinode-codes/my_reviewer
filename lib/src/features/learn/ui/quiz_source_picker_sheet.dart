import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/services/generate_quiz_flow.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker/create_mode_selector.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker/document_groups_list.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker/json_import_body.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker/notes_input_body.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker/source_picker_action_footer.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

sealed class SourcePickerOutcome {
  const SourcePickerOutcome();
}

final class PickedGenerationSource extends SourcePickerOutcome {
  const PickedGenerationSource(this.source);
  final QuizGenerationSource source;
}

final class CompletedJsonImport extends SourcePickerOutcome {
  const CompletedJsonImport(this.summary);
  final QuizImportSummary summary;
}

/// Opens a modal sheet to either generate questions from scanned documents /
/// notes or import a deck/questions from JSON.
abstract final class QuizSourcePickerFlow {
  static Future<bool> run(BuildContext context, {String? targetDeckId}) async {
    final controller = QuizSourcePickerController(targetDeckId: targetDeckId);
    final messenger = ScaffoldMessenger.of(context);
    ModalRoute<dynamic>? activeRoute;

    try {
      while (true) {
        if (!context.mounted) return false;

        final outcome = await showModalBottomSheet<SourcePickerOutcome>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (sheetContext) {
            activeRoute = ModalRoute.of(sheetContext);
            return ChangeNotifierProvider.value(
              value: controller,
              child: const QuizSourcePickerSheet(),
            );
          },
        );

        if (outcome == null || !context.mounted) {
          return false;
        }

        switch (outcome) {
          case CompletedJsonImport(:final summary):
            final totalQuestions =
                summary.questionsCreated + summary.questionsDeduplicated;
            final message = summary.decksCreated > 0
                ? t.learn.sourcePicker.importSection.importedDecks(
                    n: summary.decksCreated,
                    questions: totalQuestions,
                  )
                : t.learn.sourcePicker.importSection.importedQuestions(
                    n: totalQuestions,
                  );
            messenger.showSnackBar(SnackBar(content: Text(message)));
            return true;

          case PickedGenerationSource(:final source):
            final scopedSource = targetDeckId == null
                ? source
                : QuizGenerationSource(
                    docIds: source.docIds,
                    sourceGroupId: source.sourceGroupId,
                    sourceText: source.sourceText,
                    targetDeckId: targetDeckId,
                  );

            final queued = await GenerateQuizFlow.run(
              context,
              source: scopedSource,
            );
            if (queued) {
              return true;
            }
        }
      }
    } finally {
      final completed = activeRoute?.completed;
      if (completed != null) {
        unawaited(completed.whenComplete(controller.dispose));
      } else {
        controller.dispose();
      }
    }
  }
}

class QuizSourcePickerSheet extends StatelessWidget {
  const QuizSourcePickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<QuizSourcePickerController, QuizCreateMode>(
      (c) => c.mode,
    );
    final tab = context.select<QuizSourcePickerController, QuizSourceTab>(
      (c) => c.tab,
    );
    final isAppending = context.select<QuizSourcePickerController, bool>(
      (c) => c.targetDeckId != null,
    );
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isAppending
                            ? t.learn.sourcePicker.appendTitle
                            : t.learn.sourcePicker.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isAppending
                            ? t.learn.sourcePicker.appendDisclaimer
                            : t.learn.sourcePicker.subtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppPadding.all),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  const CreateModeSelector(),
                  if (mode == QuizCreateMode.generate) ...[
                    const SizedBox(height: AppSpacing.md),
                    const GenerateSourceChips(),
                  ],
                ],
              ),
            ),
            Flexible(
              child: switch (mode) {
                QuizCreateMode.generate => switch (tab) {
                  QuizSourceTab.documents => const DocumentGroupsList(),
                  QuizSourceTab.notes => const NotesInputBody(),
                },
                QuizCreateMode.importJson => const JsonImportBody(),
              },
            ),
            const SourcePickerActionFooter(),
          ],
        ),
      ),
    );
  }
}
