import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class NotesInputBody extends StatelessWidget {
  const NotesInputBody({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<QuizSourcePickerController>();
    final strings = t.learn.sourcePicker.notesInput;

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(AppPadding.all),
      child: TextField(
        controller: controller.notesController,
        onChanged: (_) => controller.onNotesChanged(),
        minLines: 8,
        maxLines: 14,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: strings.label,
          hintText: strings.hint,
          alignLabelWithHint: true,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
