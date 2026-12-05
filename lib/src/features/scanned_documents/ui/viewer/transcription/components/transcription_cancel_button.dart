import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Cancels the transcription job of the document [docId].
///
/// Moved as-is from the queued view so every transcription state cancels the
/// same way.
class TranscriptionCancelButton extends StatelessWidget {
  const TranscriptionCancelButton({super.key, required this.docId});

  final String docId;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        final messenger = ScaffoldMessenger.of(context);
        final controller = context.read<PageViewerController>();
        final doc = controller.loaded.entries
            .where((e) => e.value.id == docId)
            .first;
        final transcriptionController = context
            .read<PageViewerTranscriptionController>();

        unawaited(
          transcriptionController.cancel(doc.value).catchError((Object err) {
            if (!context.mounted) {
              return;
            }

            messenger.showSnackBar(SnackBar(content: Text(err.toString())));
          }),
        );
      },
      icon: const Icon(Icons.refresh_outlined),
      label: Text(t.common.actions.cancel),
    );
  }
}
