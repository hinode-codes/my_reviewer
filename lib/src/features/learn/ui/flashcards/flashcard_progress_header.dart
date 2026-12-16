import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class FlashcardProgressHeader extends StatelessWidget {
  const FlashcardProgressHeader({
    super.key,
    required this.cardsLeft,
    required this.progress,
  });

  final int cardsLeft;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.learn.flashcards.cardsLeft(count: cardsLeft),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: progress, minHeight: 8),
        ),
      ],
    );
  }
}
