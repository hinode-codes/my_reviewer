// ui/move/move_documents_flow.dart
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/move_destination_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/move_blocked_exception.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/move_outcome.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_group_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/move_destination_sheet.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/move_task_messages.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/task_dialog.dart';
import 'package:provider/provider.dart';

/// Pick a destination, confirm, then move. Null when cancelled or failed.
abstract final class MoveDocumentsFlow {
  static Future<MoveOutcome?> run(
    BuildContext context, {
    required String fromGroupId,
    required List<String> documentIds,
  }) async {
    final controller = MoveDestinationController(
      fromGroupId: fromGroupId,
      documentIds: documentIds,
    );
    TaskController<MoveOutcome>? task;

    try {
      final destination = await showModalBottomSheet<ScannedDocumentGroupModel>(
        context: context,
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: const MoveDestinationSheet(),
        ),
      );

      if (destination == null || !context.mounted) {
        return null;
      }

      final choice = await ConfirmationDialog.show(
        context,
        title: t.docs.move.dialogs.confirm.title(group: destination.name),
        message: t.docs.move.dialogs.confirm.message(n: documentIds.length),
        confirmLabel: t.common.actions.confirm,
        cancelLabel: t.common.actions.cancel,
      );

      if (choice != ConfirmChoice.confirm || !context.mounted) {
        return null;
      }

      final messages = MoveTaskMessages();

      final running = task = TaskController<MoveOutcome>((_) async {
        messages.reset();

        try {
          return await controller.move(destination.id);
        } on MoveBlockedException {
          // Set before rethrowing: the dialog rebuilds when the status flips to
          // failed, and must already see the reason by then.
          messages.markBlocked();
          rethrow;
        }
      });

      final status = await TaskDialog.run(
        context,
        task: running,
        kind: TaskKind.move,
        messages: messages,
      );

      return status == TaskStatus.succeeded
          ? running.result as MoveOutcome
          : null;
    } finally {
      controller.dispose();
      task?.dispose();
    }
  }
}
