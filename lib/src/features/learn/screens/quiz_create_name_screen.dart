import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_creation_session_controller.dart';
import 'package:my_reviewer/src/features/learn/models/deck_name_validation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_action_state.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/quiz_create_action_bar.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Step 1 of creating a new deck: name it. The field starts with a random
/// name and Continue stays disabled while the name is empty.
class QuizCreateNameScreen extends StatelessWidget {
  const QuizCreateNameScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final session = context.read<QuizCreationSessionController>();
    final validation = context
        .select<QuizCreationSessionController, DeckNameValidation>(
          (c) => c.validation,
        );
    final strings = t.learn.create.name;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppPadding.all),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.subtitle, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: session.deckNameController,
              onChanged: (_) {
                session.onNameChanged();
                // Buzz only when this edit leaves the name empty (the error state).
                // Keeping it here instead of in build avoids repeat haptics on rebuilds.
                if (session.validation == DeckNameValidation.empty) {
                  HapticFeedback.warningNotification();
                }
              },

              onSubmitted: (_) {
                if (session.canContinue) onContinue();
              },
              enableInlinePrediction: true,
              autofocus: true,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: strings.label,
                hintText: strings.hint,
                border: const OutlineInputBorder(),
                errorText: switch (validation) {
                  DeckNameValidation.valid => null,
                  DeckNameValidation.empty => strings.errors.empty,
                },
                suffixIcon: IconButton(
                  tooltip: strings.shuffle,
                  icon: const Icon(Icons.casino_outlined),
                  onPressed: session.shuffleName,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: QuizCreateActionBar(
        label: t.learn.sourcePicker.actions.continueNext,
        state: switch (validation) {
          DeckNameValidation.valid => QuizCreateActionState.enabled,
          DeckNameValidation.empty => QuizCreateActionState.disabled,
        },
        onPressed: onContinue,
      ),
    );
  }
}
