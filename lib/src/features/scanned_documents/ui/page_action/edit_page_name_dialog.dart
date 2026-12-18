import 'package:flutter/services.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Prompts to rename the current document and persists only its `name`.
Future<void> showEditPageNameFlow(BuildContext context) async {
  final doc = context.read<PageViewerController>().currentDoc;

  if (doc == null) {
    return;
  }

  final messenger = ScaffoldMessenger.of(context);
  final newName = await EditPageNameDialog.show(context, initialName: doc.name);

  if (newName == null || newName == doc.name || !context.mounted) {
    return;
  }

  try {
    await getIt<IScannedDocumentWriteRepository>().updateScannedDocument(
      documentId: doc.id,
      newDocumentName: newName,
    );
  } catch (err) {
    logger.error('Failed to rename document ${doc.id}: $err');
    messenger.showSnackBar(SnackBar(content: Text(t.common.status.failed)));
  }
}

/// Modal dialog that edits only a document's display name.
class EditPageNameDialog extends StatefulWidget {
  const EditPageNameDialog({super.key, required this.initialName});

  final String initialName;

  static Future<String?> show(
    BuildContext context, {
    required String initialName,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => EditPageNameDialog(initialName: initialName),
    );
  }

  @override
  State<EditPageNameDialog> createState() => _EditPageNameDialogState();
}

class _EditPageNameDialogState extends State<EditPageNameDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();

    if (trimmed.isEmpty) {
      HapticFeedback.warningNotification();
      setState(() {
        _errorText = t.docs.scan.preview.fields.docName.errors.empty;
      });
      return;
    }

    Navigator.pop(context, trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(t.docs.viewer.dialogs.editName.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        onChanged: (_) {
          if (_errorText != null) {
            setState(() {
              _errorText = null;
            });
          }
        },
        decoration: InputDecoration(
          labelText: t.docs.scan.preview.fields.docName.label,
          hintText: t.docs.scan.preview.fields.docName.placeholder,
          errorText: _errorText,
          prefixIcon: const Icon(Icons.edit_outlined),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.docs.viewer.dialogs.editName.actions.cancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(t.docs.viewer.dialogs.editName.actions.save),
        ),
      ],
    );
  }
}
