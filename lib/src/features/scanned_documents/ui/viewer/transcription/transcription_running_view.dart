import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/streaming_cursor.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/streaming_cursor_markdown.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/transcription_cancel_button.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class TranscriptionRunningView extends StatefulWidget {
  const TranscriptionRunningView({
    super.key,
    required this.state,
    required this.docId,
  });

  final PageTranscriptionRunning state;
  final String docId;

  @override
  State<TranscriptionRunningView> createState() =>
      _TranscriptionRunningViewState();
}

class _TranscriptionRunningViewState extends State<TranscriptionRunningView> {
  final _scrollController = ScrollController();
  bool _userScrolledUp = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    _userScrolledUp =
        (pos.maxScrollExtent - pos.pixels) >
        TranscriptionUiConstants.autoScrollThresholdPx;
  }

  @override
  void didUpdateWidget(TranscriptionRunningView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.state.partialOutput != oldWidget.state.partialOutput &&
        !_userScrolledUp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) {
          return;
        }

        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: TranscriptionUiConstants.autoScrollDuration,
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The cancel button sits outside the scroll view on purpose: the text
    // auto-scrolls to the bottom while streaming, so a button inside it would
    // scroll out of reach.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: TranscriptionCancelButton(docId: widget.docId),
          ),
        ),
        Expanded(child: _buildBody(context)),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    final text = widget.state.partialOutput;

    if (text.isEmpty) {
      return const _ThinkingSkeleton();
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final placement = StreamingCursorMarkdown.placementFor(text);

    return SelectionArea(
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: TranscriptionUiConstants.contentPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MarkdownBody(
              data: switch (placement) {
                StreamingCursorPlacement.inline =>
                  StreamingCursorMarkdown.withMarker(text),
                StreamingCursorPlacement.below => text,
              },
              extensionSet: md.ExtensionSet.gitHubWeb,
              selectable: false,
              inlineSyntaxes: StreamingCursorMarkdown.inlineSyntaxes,
              builders: StreamingCursorMarkdown.builders,
              styleSheet: MarkdownStyleSheet(
                p: theme.textTheme.bodyLarge?.copyWith(
                  height: TranscriptionUiConstants.transcriptionLineHeight,
                ),
                blockquoteDecoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  border: Border(
                    left: BorderSide(color: scheme.primary, width: 2),
                  ),
                ),
                codeblockDecoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            if (placement == StreamingCursorPlacement.below) ...[
              const SizedBox(height: 8),
              const StreamingCursor(
                height: TranscriptionUiConstants.streamingCursorFallbackHeight,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThinkingSkeleton extends StatefulWidget {
  const _ThinkingSkeleton();

  @override
  State<_ThinkingSkeleton> createState() => _ThinkingSkeletonState();
}

class _ThinkingSkeletonState extends State<_ThinkingSkeleton>
    with SingleTickerProviderStateMixin {
  static const _lineWidthFactors = [0.92, 0.85, 0.95, 0.62];

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: TranscriptionUiConstants.skeletonPulseDuration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: TranscriptionUiConstants.viewPadding,
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.25, end: 0.85).animate(_pulse),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  t.docs.transcription.status.warmingUp,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final factor in _lineWidthFactors) ...[
              FractionallySizedBox(
                widthFactor: factor,
                child: Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
