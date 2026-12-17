import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_action_state.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

/// Bottom primary button shared by every screen of the create flow. Knows
/// nothing about any controller: it takes a label, a state and a callback.
class QuizCreateActionBar extends StatelessWidget {
  const QuizCreateActionBar({
    super.key,
    required this.label,
    required this.state,
    required this.onPressed,
  });

  final String label;
  final QuizCreateActionState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppPadding.all,
          AppSpacing.sm,
          AppPadding.all,
          AppPadding.all,
        ),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: switch (state) {
              QuizCreateActionState.enabled => onPressed,
              QuizCreateActionState.disabled ||
              QuizCreateActionState.busy => null,
            },
            child: switch (state) {
              QuizCreateActionState.busy => CircularProgressIndicator.adaptive(
                semanticsLabel: t.common.status.loading,
              ),
              QuizCreateActionState.enabled ||
              QuizCreateActionState.disabled => Text(label),
            },
          ),
        ),
      ),
    );
  }
}
