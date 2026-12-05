import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/live_elapsed_text.dart';

class TranscriptionMetadataBar extends StatelessWidget {
  const TranscriptionMetadataBar({super.key, required this.state});

  final PageTranscriptionState state;

  @override
  Widget build(BuildContext context) {
    final chips = _buildChips(context);
    if (chips.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: TranscriptionUiConstants.barPadding,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 0.5,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (int i = 0; i < chips.length; i++) ...[
              if (i > 0)
                const SizedBox(width: TranscriptionUiConstants.chipGap),
              chips[i],
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildChips(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium;
    final tr = t.docs.transcription;

    return switch (state) {
      PageTranscriptionSucceeded(
        :final wordCount,
        :final readingTimeMs,
        :final timeMsToTranscribe,
      ) =>
        [
          _MetaChip(
            icon: Icons.notes_outlined,
            label: Text(tr.stats.wordCount(n: wordCount), style: labelStyle),
          ),
          _MetaChip(
            icon: Icons.schedule_outlined,
            label: Text(
              tr.stats.readTime(seconds: (readingTimeMs / 1000).ceil()),
              style: labelStyle,
            ),
          ),
          _MetaChip(
            icon: Icons.bolt_outlined,
            label: Text(
              tr.stats.transcribeTime(
                seconds: (timeMsToTranscribe / 1000).round(),
              ),
              style: labelStyle,
            ),
          ),
        ],

      PageTranscriptionRunning(:final wordCount, :final elapsedMs) => [
        _MetaChip(
          icon: Icons.auto_awesome,
          accentColor: scheme.primary,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${tr.status.streaming} · ', style: labelStyle),
              LiveElapsedText(
                isRunning: true,
                initialElapsedMs: elapsedMs,
                style: labelStyle,
              ),
            ],
          ),
        ),
        _MetaChip(
          icon: Icons.notes_outlined,
          label: Text(tr.stats.wordCount(n: wordCount), style: labelStyle),
        ),
      ],

      PageTranscriptionQueued(:final queueNumber) => [
        _MetaChip(
          icon: Icons.hourglass_top_outlined,
          label: Text(
            tr.status.queuedAtPosition(position: queueNumber),
            style: labelStyle,
          ),
        ),
      ],

      PageTranscriptionResumed(:final elapsedMs) => [
        _MetaChip(
          icon: Icons.play_circle_outline_outlined,
          accentColor: scheme.primary,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${tr.status.partialPreview} (', style: labelStyle),
              LiveElapsedText(
                isRunning: false,
                finalElapsedMs: elapsedMs,
                style: labelStyle,
              ),
              Text(')', style: labelStyle),
            ],
          ),
        ),
      ],
      PageTranscriptionRetrying(
        :final attempts,
        :final maxAttempts,
        :final queueNumber,
      ) =>
        [
          _MetaChip(
            icon: Icons.refresh_outlined,
            accentColor: scheme.tertiary,
            label: Text(
              '${tr.status.retryAttempt(attempt: attempts, max: maxAttempts)} · ${tr.status.queuedAtPosition(position: queueNumber)}',
              style: labelStyle,
            ),
          ),
        ],

      PageTranscriptionCancelled(:final elapsedMs) => [
        _MetaChip(
          icon: Icons.cancel_outlined,
          label: LiveElapsedText(
            isRunning: false,
            finalElapsedMs: elapsedMs,
            style: labelStyle,
          ),
        ),
      ],
      PageTranscriptionDead() => [
        _MetaChip(
          icon: Icons.error_outline_outlined,
          accentColor: scheme.error,
          label: Text(
            tr.errors.failedTitle,
            style: labelStyle?.copyWith(color: scheme.error),
          ),
        ),
      ],

      _ => const [],
    };
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label, this.accentColor});

  final IconData icon;
  final Widget label;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = accentColor ?? scheme.onSurfaceVariant;

    return Container(
      padding: TranscriptionUiConstants.chipPadding,
      decoration: BoxDecoration(
        color: accentColor != null
            ? accentColor!.withValues(alpha: 0.10)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(
          TranscriptionUiConstants.chipRadius,
        ),
        border: Border.all(
          color: accentColor != null
              ? accentColor!.withValues(alpha: 0.3)
              : scheme.outlineVariant,
          width: 0.75,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: TranscriptionUiConstants.chipIconSize, color: tint),
          const SizedBox(width: TranscriptionUiConstants.iconTextGap),
          label,
        ],
      ),
    );
  }
}
