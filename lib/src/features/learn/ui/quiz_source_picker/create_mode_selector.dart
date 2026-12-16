import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class CreateModeSelector extends StatelessWidget {
  const CreateModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<QuizSourcePickerController, QuizCreateMode>(
      (c) => c.mode,
    );
    final strings = t.learn.sourcePicker.modes;

    return SegmentedButton<QuizCreateMode>(
      segments: [
        ButtonSegment(
          value: QuizCreateMode.generate,
          icon: const Icon(Icons.auto_awesome_outlined),
          label: Text(strings.generate),
        ),
        ButtonSegment(
          value: QuizCreateMode.importJson,
          icon: const Icon(Icons.file_upload_outlined),
          label: Text(strings.importJson),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          context.read<QuizSourcePickerController>().setMode(selection.first);
        }
      },
    );
  }
}

class GenerateSourceChips extends StatelessWidget {
  const GenerateSourceChips({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select<QuizSourcePickerController, QuizSourceTab>(
      (c) => c.tab,
    );
    final strings = t.learn.sourcePicker.tabs;

    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        ChoiceChip(
          avatar: const Icon(Icons.document_scanner_outlined),
          label: Text(strings.documents),
          selected: tab == QuizSourceTab.documents,
          showCheckmark: false,
          onSelected: (_) => context.read<QuizSourcePickerController>().setTab(
            QuizSourceTab.documents,
          ),
        ),
        ChoiceChip(
          avatar: const Icon(Icons.notes_outlined),
          label: Text(strings.notes),
          selected: tab == QuizSourceTab.notes,
          showCheckmark: false,
          onSelected: (_) => context.read<QuizSourcePickerController>().setTab(
            QuizSourceTab.notes,
          ),
        ),
      ],
    );
  }
}
