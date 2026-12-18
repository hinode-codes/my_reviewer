import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/task_dialog.dart';

Future<bool> confirmAndDeleteStats<R>(
  BuildContext context, {
  required DeletePromptCopy prompt,
  required TaskController<R> Function() buildTask,
  VoidCallback? onSucceeded,
}) async {
  final choice = await ConfirmationDialog.show(
    context,
    title: prompt.title,
    message: prompt.message,
    confirmLabel: t.common.actions.delete,
    cancelLabel: t.common.actions.cancel,
    tone: ConfirmTone.destructive,
  );

  if (choice != ConfirmChoice.confirm || !context.mounted) {
    return false;
  }

  final status = await TaskDialog.run(
    context,
    task: buildTask(),
    kind: TaskKind.delete,
  );

  if (status == TaskStatus.succeeded) {
    onSucceeded?.call();
    return true;
  }
  return false;
}
