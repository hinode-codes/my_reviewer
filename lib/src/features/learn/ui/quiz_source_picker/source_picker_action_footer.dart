import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker_sheet.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class SourcePickerActionFooter extends StatelessWidget {
  const SourcePickerActionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<QuizSourcePickerController, QuizCreateMode>(
      (c) => c.mode,
    );
    final canContinue = context.select<QuizSourcePickerController, bool>(
      (c) => c.canContinue,
    );
    final selectedPages = context.select<QuizSourcePickerController, int>(
      (c) => c.selectedPageCount,
    );
    final tab = context.select<QuizSourcePickerController, QuizSourceTab>(
      (c) => c.tab,
    );
    final isImporting = context.select<QuizSourcePickerController, bool>(
      (c) => c.isImporting,
    );

    final label = switch (mode) {
      QuizCreateMode.generate =>
        tab == QuizSourceTab.documents && selectedPages > 0
            ? t.learn.sourcePicker.actions.continueWithPages(n: selectedPages)
            : t.learn.sourcePicker.actions.continueNext,
      QuizCreateMode.importJson => t.learn.sourcePicker.actions.importDeck,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppPadding.all,
        AppSpacing.sm,
        AppPadding.all,
        AppPadding.all,
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: canContinue ? () => _onPressed(context, mode) : null,
          child: isImporting
              ? CircularProgressIndicator.adaptive(
                  semanticsLabel: t.common.status.loading,
                )
              : Text(label),
        ),
      ),
    );
  }

  Future<void> _onPressed(BuildContext context, QuizCreateMode mode) async {
    final controller = context.read<QuizSourcePickerController>();
    final navigator = Navigator.of(context);

    if (mode == QuizCreateMode.generate) {
      final source = controller.buildSource();
      if (source != null) {
        navigator.pop(PickedGenerationSource(source));
      }
      return;
    }

    final summary = await controller.importJson(
      fallbackDeckName: t.learn.sourcePicker.importSection.defaultDeckName,
    );
    if (summary != null && context.mounted) {
      navigator.pop(CompletedJsonImport(summary));
    }
  }
}
