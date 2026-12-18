import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';

final class SelectionCoverageAction {
  const SelectionCoverageAction({
    required this.label,
    required this.icon,
    required this.tooltip,
  });

  final String label;
  final IconData icon;
  final String tooltip;
}

final class DeletePromptCopy {
  const DeletePromptCopy({required this.title, required this.message});

  final String title;
  final String message;
}

abstract final class StatsSelectionUiMapper {
  static SelectionCoverageAction coverageAction(SelectionCoverage coverage) {
    final selectionStrings = t.learn.main.stats.selection;
    final commonTooltips = t.common.selection.tooltips;

    return switch (coverage) {
      SelectionCoverage.all => SelectionCoverageAction(
        label: selectionStrings.unselectAll,
        icon: Icons.deselect_rounded,
        tooltip: commonTooltips.deselectAll,
      ),
      SelectionCoverage.partial => SelectionCoverageAction(
        label: selectionStrings.selectAll,
        icon: Icons.select_all_rounded,
        tooltip: commonTooltips.selectAll,
      ),
    };
  }

  static DeletePromptCopy deleteAttemptsPrompt(int attemptCount) {
    final deleteStrings = t.learn.main.stats.selection.deleteDialog;
    return DeletePromptCopy(
      title: deleteStrings.title(n: attemptCount),
      message: deleteStrings.attemptsMessage(n: attemptCount),
    );
  }

  static DeletePromptCopy deleteDecksPrompt(
    List<DeckQuizStatsSummary> selected,
  ) {
    final deleteStrings = t.learn.main.stats.selection.deleteDialog;
    final totalAttempts = selected.fold<int>(
      0,
      (sum, summary) => sum + summary.attemptCount,
    );
    return DeletePromptCopy(
      title: deleteStrings.title(n: totalAttempts),
      message: deleteStrings.decksMessage(n: selected.length),
    );
  }
}
