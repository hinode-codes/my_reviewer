import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/dialogs/confirmation.dart';
import 'package:my_reviewer/src/shared/ui/dialogs/confirmation_dialog.dart';

enum AttemptResumeDecision { continueAttempt, restartAttempt }

abstract final class AttemptResumePrompt {
  static Future<AttemptResumeDecision> show(
    BuildContext context, {
    required AttemptMode mode,
    required int answeredCount,
    required int totalCount,
  }) async {
    final copy = t.learn.attemptResumeDialog;
    final title = switch (mode) {
      AttemptMode.flashcards => copy.flashcardsTitle,
      AttemptMode.quiz => copy.quizTitle,
    };

    final choice = await ConfirmationDialog.show(
      context,
      title: title,
      message: copy.message(answered: answeredCount, total: totalCount),
      confirmLabel: copy.continueAction,
      cancelLabel: copy.restartAction,
    );

    return choice == ConfirmChoice.confirm
        ? AttemptResumeDecision.continueAttempt
        : AttemptResumeDecision.restartAttempt;
  }
}
