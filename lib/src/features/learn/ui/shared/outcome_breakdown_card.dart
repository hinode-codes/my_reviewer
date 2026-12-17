import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

class OutcomeBreakdownCard extends StatefulWidget {
  const OutcomeBreakdownCard({
    super.key,
    required this.title,
    required this.buckets,
    required this.correctLabel,
    required this.skippedLabel,
    required this.incorrectLabel,
    this.correctColor = const Color(0xFF16A34A),
    this.skippedColor = const Color(0xFF6B7280),
    this.incorrectColor = const Color(0xFFDC2626),
    this.collapsible = false,
    this.initiallyExpanded = true,
  });

  final String title;
  final List<QuizBreakdownBucket> buckets;
  final String correctLabel;
  final String skippedLabel;
  final String incorrectLabel;
  final Color correctColor;
  final Color skippedColor;
  final Color incorrectColor;
  final bool collapsible;
  final bool initiallyExpanded;

  @override
  State<OutcomeBreakdownCard> createState() => _OutcomeBreakdownCardState();
}

class _OutcomeBreakdownCardState extends State<OutcomeBreakdownCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showBody =
        (!widget.collapsible || _isExpanded) && widget.buckets.isNotEmpty;

    final header = Padding(
      padding: const EdgeInsets.all(16),
      child: _BreakdownHeaderContent(
        title: widget.title,
        bucketCount: widget.buckets.length,
        collapsible: widget.collapsible,
        isExpanded: _isExpanded,
      ),
    );

    return Material(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.collapsible)
            Semantics(
              button: true,
              expanded: _isExpanded,
              child: InkWell(onTap: _toggleExpanded, child: header),
            )
          else
            header,
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: showBody
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < widget.buckets.length; i++) ...[
                          if (i > 0) const Divider(height: 24),
                          _BreakdownBucketItem(
                            bucket: widget.buckets[i],
                            correctLabel: widget.correctLabel,
                            incorrectLabel: widget.incorrectLabel,
                            skippedLabel: widget.skippedLabel,
                            correctColor: widget.correctColor,
                            incorrectColor: widget.incorrectColor,
                            skippedColor: widget.skippedColor,
                          ),
                        ],
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Sliver variant that lazily builds bucket items via [SliverList.separated]
/// when expanded, suitable for long category lists inside a [CustomScrollView].
class SliverOutcomeBreakdownCard extends StatefulWidget {
  const SliverOutcomeBreakdownCard({
    super.key,
    required this.title,
    required this.buckets,
    required this.correctLabel,
    required this.skippedLabel,
    required this.incorrectLabel,
    this.correctColor = const Color(0xFF16A34A),
    this.skippedColor = const Color(0xFF6B7280),
    this.incorrectColor = const Color(0xFFDC2626),
    this.collapsible = false,
    this.initiallyExpanded = true,
  });

  final String title;
  final List<QuizBreakdownBucket> buckets;
  final String correctLabel;
  final String skippedLabel;
  final String incorrectLabel;
  final Color correctColor;
  final Color skippedColor;
  final Color incorrectColor;
  final bool collapsible;
  final bool initiallyExpanded;

  @override
  State<SliverOutcomeBreakdownCard> createState() =>
      _SliverOutcomeBreakdownCardState();
}

class _SliverOutcomeBreakdownCardState
    extends State<SliverOutcomeBreakdownCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showBody =
        (!widget.collapsible || _isExpanded) && widget.buckets.isNotEmpty;

    final headerContent = Padding(
      padding: EdgeInsets.fromLTRB(14, 14, 14, showBody ? 16 : 14),
      child: _BreakdownHeaderContent(
        title: widget.title,
        bucketCount: widget.buckets.length,
        collapsible: widget.collapsible,
        isExpanded: _isExpanded,
      ),
    );

    return DecoratedSliver(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant, width: 2),
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(2, 2, 2, showBody ? 0 : 2),
              child: Material(
                color: colorScheme.surfaceContainerLow,
                borderRadius: showBody
                    ? const BorderRadius.vertical(top: Radius.circular(14))
                    : BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: widget.collapsible
                    ? Semantics(
                        button: true,
                        expanded: _isExpanded,
                        child: InkWell(
                          onTap: _toggleExpanded,
                          child: headerContent,
                        ),
                      )
                    : headerContent,
              ),
            ),
          ),
          if (showBody)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverList.separated(
                itemCount: widget.buckets.length,
                separatorBuilder: (context, index) => const Divider(height: 24),
                itemBuilder: (context, index) => _BreakdownBucketItem(
                  bucket: widget.buckets[index],
                  correctLabel: widget.correctLabel,
                  incorrectLabel: widget.incorrectLabel,
                  skippedLabel: widget.skippedLabel,
                  correctColor: widget.correctColor,
                  incorrectColor: widget.incorrectColor,
                  skippedColor: widget.skippedColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BreakdownHeaderContent extends StatelessWidget {
  const _BreakdownHeaderContent({
    required this.title,
    required this.bucketCount,
    required this.collapsible,
    required this.isExpanded,
  });

  final String title;
  final int bucketCount;
  final bool collapsible;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (collapsible) ...[
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$bucketCount',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          AnimatedRotation(
            turns: isExpanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: Icon(
              Icons.expand_more_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _BreakdownBucketItem extends StatelessWidget {
  const _BreakdownBucketItem({
    required this.bucket,
    required this.correctLabel,
    required this.incorrectLabel,
    required this.skippedLabel,
    required this.correctColor,
    required this.incorrectColor,
    required this.skippedColor,
  });

  final QuizBreakdownBucket bucket;
  final String correctLabel;
  final String incorrectLabel;
  final String skippedLabel;
  final Color correctColor;
  final Color incorrectColor;
  final Color skippedColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          bucket.label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _BreakdownOutcomeRow(
          color: correctColor,
          label: correctLabel,
          count: bucket.correct,
        ),
        const SizedBox(height: AppSpacing.xs),
        _BreakdownOutcomeRow(
          color: incorrectColor,
          label: incorrectLabel,
          count: bucket.incorrect,
        ),
        const SizedBox(height: AppSpacing.xs),
        _BreakdownOutcomeRow(
          color: skippedColor,
          label: skippedLabel,
          count: bucket.skipped,
        ),
      ],
    );
  }
}

class _BreakdownOutcomeRow extends StatelessWidget {
  const _BreakdownOutcomeRow({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$count',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
