import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

class StatBadgeSpec {
  const StatBadgeSpec({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
}

class StatBadgePill extends StatelessWidget {
  const StatBadgePill({super.key, required this.spec});

  final StatBadgeSpec spec;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: spec.backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(spec.icon, size: 12, color: spec.foregroundColor),
          const SizedBox(width: AppSpacing.xs),
          Text(
            spec.label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: spec.foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class StatsBadgeWrap extends StatelessWidget {
  const StatsBadgeWrap({super.key, required this.badges});

  final List<StatBadgeSpec> badges;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [for (final badge in badges) StatBadgePill(spec: badge)],
    );
  }
}

class InlineMetaItem extends StatelessWidget {
  const InlineMetaItem({
    super.key,
    required this.icon,
    required this.label,
    this.textStyle,
    this.iconSize = 16,
  });

  final IconData icon;
  final String label;
  final TextStyle? textStyle;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = theme.colorScheme.onSurfaceVariant;
    final resolvedStyle =
        textStyle ??
        theme.textTheme.bodySmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w500,
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: fg),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: resolvedStyle),
      ],
    );
  }
}

class OutcomeCountItem extends StatelessWidget {
  const OutcomeCountItem({
    super.key,
    required this.icon,
    required this.count,
    required this.color,
    required this.semanticLabel,
  });

  final IconData icon;
  final int count;
  final Color color;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$count',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
