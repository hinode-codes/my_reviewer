// ui/move/move_task_messages.dart
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/task_dialog.dart';

/// Dialog messages for a move, with a failure reason the flow sets while the
/// task runs.
///
/// [TaskDialog] reads `failed` each time it rebuilds, so overriding the field
/// with a getter lets the text depend on why this run failed. Null falls back
/// to the dialog's generic failure message.
class MoveTaskMessages extends TaskDialogMessages {
  MoveTaskMessages();

  String? _failure;

  /// Called at the start of every run: Retry reruns the same task, and a
  /// reason from the previous attempt must not outlive it.
  void reset() => _failure = null;

  void markBlocked() => _failure = t.docs.move.errors.transcribing;

  @override
  String? get failed => _failure;
}
