import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class DeckRenameSection extends StatefulWidget {
  const DeckRenameSection({super.key});

  @override
  State<DeckRenameSection> createState() => _DeckRenameSectionState();
}

class _DeckRenameSectionState extends State<DeckRenameSection> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: context.read<DeckEditController>().draftName,
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.learn.deckEdit.renameSection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(copy.title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        TextFormField(
          controller: _textController,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: copy.nameLabel,
            hintText: copy.nameHint,
            border: const OutlineInputBorder(),
          ),
          onChanged: context.read<DeckEditController>().updateName,
        ),
      ],
    );
  }
}
