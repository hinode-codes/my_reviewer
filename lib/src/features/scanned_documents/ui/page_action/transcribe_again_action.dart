import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

import 'current_transcription.dart';
import 'page_action_button.dart';

/// Re-queues the page's transcription after a confirmation. Dimmed until the
/// page has a finished transcription.
class TranscribeAgainAction extends StatelessWidget {
  const TranscribeAgainAction({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watchCurrentSucceededTranscription();

    return PageActionButton(
      icon: Icons.refresh_outlined,
      label: t.docs.transcription.actions.transcribeAgain,
      onPressed: state == null ? null : () => _transcribeAgain(context),
    );
  }

  Future<void> _transcribeAgain(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: t.docs.transcription.dialogs.transcribeAgain.title,
      message: t.docs.transcription.dialogs.transcribeAgain.message,
      confirmLabel:
          t.docs.transcription.dialogs.transcribeAgain.actions.confirm,
      cancelLabel: t.docs.transcription.dialogs.transcribeAgain.actions.cancel,
    );

    if (!context.mounted) {
      return;
    }

    if (confirmed == ConfirmChoice.confirm) {
      // The doc is read after the dialog, not before: the user may have
      // swiped to another page while it was open, and the page being
      // re-transcribed is the one on screen when they confirm.
      final viewer = context.read<PageViewerController>();
      final doc = viewer.docAt(viewer.currentIndex);

      if (doc == null) {
        return;
      }

      // The job may have been deleted from the jobs page while the
      // transcription stayed, so the controller picks requeue or enqueue.
      context.read<PageViewerTranscriptionController>().transcribeAgain(doc);
    }
  }
}
