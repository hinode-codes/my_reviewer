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
  DeckEditController? _deckEditController;

  @override
  void initState() {
    super.initState();
    final controller = context.read<DeckEditController>();
    _deckEditController = controller;
    _textController = TextEditingController(text: controller.draftName);
    controller.addListener(_syncFromController);
  }

  void _syncFromController() {
    final draftName = _deckEditController?.draftName;
    if (draftName == null || _textController.text == draftName) return;
    _textController.value = TextEditingValue(
      text: draftName,
      selection: TextSelection.collapsed(offset: draftName.length),
    );
  }

  @override
  void dispose() {
    _deckEditController?.removeListener(_syncFromController);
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
