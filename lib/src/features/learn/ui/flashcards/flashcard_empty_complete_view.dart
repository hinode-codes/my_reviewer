import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class FlashcardEmptyCompleteView extends StatelessWidget {
  const FlashcardEmptyCompleteView({
    super.key,
    required this.message,
    required this.secondaryLabel,
    required this.onTryQuiz,
    required this.onSecondaryAction,
  });

  final String message;
  final String secondaryLabel;
  final VoidCallback onTryQuiz;
  final VoidCallback onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = t.learn.flashcards.complete;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.style_outlined, size: 48),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onTryQuiz,
                icon: const Icon(Icons.quiz_outlined),
                label: Text(copy.tryQuiz),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onSecondaryAction,
                icon: const Icon(Icons.refresh_outlined),
                label: Text(secondaryLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
