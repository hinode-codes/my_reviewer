import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/current_transcription.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/edit_page_name_dialog.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/move_page_action.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/page_action_button.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

enum _PageMoreMenuItem { move, edit, transcribe, details }

/// Bottom-bar "More" popup menu shared by the image and transcription viewers:
/// Move, Edit, Transcribe, Details.
class PageMoreMenuAction extends StatelessWidget {
  const PageMoreMenuAction({super.key});

  @override
  Widget build(BuildContext context) {
    final docId = context.select<PageViewerController, String?>(
      (c) => c.docAt(c.currentIndex)?.id,
    );
    final transcriptionState = context.watchCurrentTranscriptionState();
    final hasDoc = docId != null;
    final canTranscribe =
        hasDoc && (transcriptionState?.canTranscribe ?? false);
    final isRetranscribe = transcriptionState is PageTranscriptionSucceeded;

    return PopupMenuButton<_PageMoreMenuItem>(
      enabled: hasDoc,
      tooltip: t.docs.viewer.actions.more,
      onSelected: (item) => _onSelected(context, item),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _PageMoreMenuItem.move,
          enabled: hasDoc,
          child: _MenuRow(
            icon: Icons.drive_file_move_outlined,
            label: t.docs.move.tooltips.page,
          ),
        ),
        PopupMenuItem(
          value: _PageMoreMenuItem.edit,
          enabled: hasDoc,
          child: _MenuRow(
            icon: Icons.edit_outlined,
            label: t.docs.viewer.actions.edit,
          ),
        ),
        PopupMenuItem(
          value: _PageMoreMenuItem.transcribe,
          enabled: canTranscribe,
          child: _MenuRow(
            icon: isRetranscribe
                ? Icons.refresh_outlined
                : Icons.document_scanner_outlined,
            label: t.docs.transcription.actions.transcribeAgain,
          ),
        ),
        PopupMenuItem(
          value: _PageMoreMenuItem.details,
          enabled: hasDoc,
          child: _MenuRow(
            icon: Icons.info_outline,
            label: t.docs.viewer.actions.details,
          ),
        ),
      ],
      child: IgnorePointer(
        child: PageActionButton(
          icon: Icons.more_vert,
          label: t.docs.viewer.actions.more,
          onPressed: hasDoc ? () {} : null,
        ),
      ),
    );
  }

  Future<void> _onSelected(BuildContext context, _PageMoreMenuItem item) async {
    switch (item) {
      case _PageMoreMenuItem.move:
        await moveCurrentPage(context);
      case _PageMoreMenuItem.edit:
        await showEditPageNameFlow(context);
      case _PageMoreMenuItem.transcribe:
        await _transcribe(context);
      case _PageMoreMenuItem.details:
        await _openDetails(context);
    }
  }

  Future<void> _transcribe(BuildContext context) async {
    final viewer = context.read<PageViewerController>();
    final transcription = context.read<PageViewerTranscriptionController>();
    final doc = viewer.docAt(viewer.currentIndex);

    if (doc == null) {
      return;
    }

    final state = transcription.stateFor(doc.id);

    switch (state) {
      case PageTranscriptionNone():
        await transcription.enqueue(doc);
      case PageTranscriptionCancelled(:final jobId):
      case PageTranscriptionDead(:final jobId):
        await transcription.requeue(jobId);
      case PageTranscriptionSucceeded():
        final confirmed = await ConfirmationDialog.show(
          context,
          title: t.docs.transcription.dialogs.transcribeAgain.title,
          message: t.docs.transcription.dialogs.transcribeAgain.message,
          confirmLabel:
              t.docs.transcription.dialogs.transcribeAgain.actions.confirm,
          cancelLabel:
              t.docs.transcription.dialogs.transcribeAgain.actions.cancel,
        );

        if (confirmed != ConfirmChoice.confirm || !context.mounted) {
          return;
        }

        // Re-read after confirmation in case the active page changed.
        final target = viewer.docAt(viewer.currentIndex);
        if (target == null) {
          return;
        }

        await transcription.transcribeAgain(target);
      case PageTranscriptionLoading() ||
          PageTranscriptionLoadFailed() ||
          PageTranscriptionQueued() ||
          PageTranscriptionResumed() ||
          PageTranscriptionRetrying() ||
          PageTranscriptionRunning():
        return;
    }
  }

  Future<void> _openDetails(BuildContext context) async {
    final viewer = context.read<PageViewerController>();
    final doc = viewer.docAt(viewer.currentIndex);

    if (doc == null) {
      return;
    }

    await DocsPageViewerDetailsRouteData(
      groupId: doc.groupId,
      docId: doc.id,
      $extra: viewer.loaded.values.toList(),
    ).push<void>(context);
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),
        const SizedBox(width: AppSpacing.md),
        Flexible(child: Text(label)),
      ],
    );
  }
}
