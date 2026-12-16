import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_detail/deck_detail_app_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_detail/deck_hero_card.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_detail/playful_mode_card.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class DeckDetailScreen extends StatelessWidget {
  const DeckDetailScreen({super.key, this.onStartQuiz, this.onStartFlashcards});

  final VoidCallback? onStartQuiz;
  final VoidCallback? onStartFlashcards;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final modes = t.learn.deckDetail.modes;

    return Scaffold(
      appBar: const DeckDetailAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(AppPadding.all),
        children: [
          const DeckHeroCard(),
          const SizedBox(height: AppSpacing.lg),
          PlayfulModeCard(
            title: modes.quiz.title,
            subtitle: modes.quiz.subtitle,
            icon: Icons.bolt_rounded,
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            borderColor: colorScheme.primary,
            onTap: onStartQuiz,
          ),
          const SizedBox(height: AppSpacing.md),
          PlayfulModeCard(
            title: modes.flashcards.title,
            subtitle: modes.flashcards.subtitle,
            icon: Icons.style_rounded,
            backgroundColor: colorScheme.tertiaryContainer,
            foregroundColor: colorScheme.onTertiaryContainer,
            borderColor: colorScheme.tertiary,
            onTap: onStartFlashcards,
          ),
        ],
      ),
    );
  }
}
