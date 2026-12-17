import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_target.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/ui/widgets/deck_cover_avatar.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class DecksSection extends StatelessWidget {
  const DecksSection({super.key, this.onOpenDeck});

  final void Function(QuizDeck deck)? onOpenDeck;

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<LearnMainController, bool>(
      (c) => c.isLoadingDecks,
    );
    final decks = context.select<LearnMainController, List<DeckSummary>>(
      (c) => c.decks,
    );

    if (isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator.adaptive()),
        ),
      );
    }

    if (decks.isEmpty) {
      return const SliverToBoxAdapter(child: _EmptyDecksState());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          sliver: SliverToBoxAdapter(
            child: Text(
              t.learn.main.decks.sectionTitle(n: decks.length),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            mainAxisExtent: 232,
          ),
          itemCount: decks.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _AddDeckTile(
                onTap: () {
                  HapticFeedback.lightImpact();
                  LearnCreateNameRouteData(target: quizCreateNewDeckTarget)
                      .push(context);
                },
              );
            }

            final summary = decks[index - 1];
            return _DeckTile(
              summary: summary,
              onTap: onOpenDeck == null
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      onOpenDeck!(summary.deck);
                    },
            );
          },
        ),
      ],
    );
  }
}

class _AddDeckTile extends StatelessWidget {
  const _AddDeckTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_rounded,
                size: 32,
                color: colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t.learn.generate.title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({required this.summary, this.onTap});

  final DeckSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final deck = summary.deck;
    final dueCount = context.select<LearnMainController, int>(
      (c) => c.dueCountForDeck(deck.id),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final decksStrings = t.learn.main.decks;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            DeckCoverAvatar(cover: deck.cover, size: 120),
            const SizedBox(height: 8),
            Text(
              deck.name,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              decksStrings.questionCount(n: summary.questionCount),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (dueCount > 0) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.style_outlined,
                      size: 12,
                      color: colorScheme.onTertiaryContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      decksStrings.dueCount(count: dueCount),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onTertiaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyDecksState extends StatelessWidget {
  const _EmptyDecksState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strings = t.learn.main.empty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          _AddDeckTile(
            onTap: () =>
                LearnCreateNameRouteData(target: quizCreateNewDeckTarget)
                    .push(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            strings.subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
