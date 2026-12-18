import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/page_action_button.dart';
import 'package:my_reviewer/src/features/scanned_documents/use_cases/delete_scanned_documents_use_case.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/models/selection/deletion.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:provider/provider.dart';

/// Deletes the page on screen after confirmation, removing the group if this
/// was its last page.
class DeletePageAction extends StatelessWidget {
  const DeletePageAction({super.key});

  @override
  Widget build(BuildContext context) {
    final docId = context.select<PageViewerController, String?>(
      (c) => c.currentDoc?.id,
    );

    return PageActionButton(
      icon: Icons.delete_outline,
      label: t.common.actions.delete,
      onPressed: docId == null ? null : () => _delete(context),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: t.common.selection.dialogs.delete.title(n: 1),
      message: t.common.selection.dialogs.delete.message,
      confirmLabel: t.common.actions.delete,
      cancelLabel: t.common.actions.cancel,
    );

    if (confirmed != ConfirmChoice.confirm || !context.mounted) {
      return;
    }

    // Read after the dialog in case the page changed while it was open.
    final viewer = context.read<PageViewerController>();
    final doc = viewer.docAt(viewer.currentIndex);

    if (doc == null) {
      return;
    }

    final router = GoRouter.of(context);
    final dialogNavigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);

    viewer.anchorBesideCurrent();

    var dialogVisible = true;
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => PopScope<void>(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator.adaptive(
                semanticsLabel: t.common.status.loading,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(t.common.status.preparing)),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      dialogVisible = false;
    });

    DeletionOutcome? outcome;
    try {
      outcome = await getIt<DeleteScannedDocumentsUseCase>()((
        groupId: doc.groupId,
        documentIds: [doc.id],
        emptyGroup: EmptyGroupPolicy.deleteGroup,
      ));
    } catch (err) {
      logger.error('Failed to delete document ${doc.id}: $err');
      messenger.showSnackBar(SnackBar(content: Text(t.common.status.failed)));
    } finally {
      if (dialogVisible && dialogNavigator.canPop()) {
        dialogNavigator.pop();
      }
    }

    if (outcome == DeletionOutcome.parentDeleted) {
      router.go(const DocsRouteData().location);
    }
  }
}
