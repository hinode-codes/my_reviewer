import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/transcription_cancel_button.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_builder.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_view.dart';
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
  double _lastTargetScroll = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final current = _scrollController.position.pixels;
    if ((_lastTargetScroll - current) >
        TranscriptionUiConstants.autoScrollThresholdPx) {
      _userScrolledUp = true;
    } else if (current >= _lastTargetScroll - 8) {
      _userScrolledUp = false;
    }
  }

  @override
  void didUpdateWidget(TranscriptionRunningView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.state.partialOutput == oldWidget.state.partialOutput ||
        _userScrolledUp) {
      return;
    }

    final items = OcrSvgBuilder.parseItems(widget.state.partialOutput);
    if (items.isEmpty) return;

    final maxY = items.fold<double>(0, (prev, e) => math.max(prev, e.ymax));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      final pos = _scrollController.position;
      final totalContentHeight = pos.maxScrollExtent + pos.viewportDimension;
      final activePixelY = (maxY / 1000.0) * totalContentHeight;
      final target = (activePixelY - pos.viewportDimension * 0.65).clamp(
        0.0,
        pos.maxScrollExtent,
      );

      if ((target - pos.pixels).abs() < 4) return;
      _lastTargetScroll = target;

      _scrollController.animateTo(
        target,
        duration: TranscriptionUiConstants.autoScrollDuration,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: TranscriptionCancelButton(docId: widget.docId),
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    final text = widget.state.partialOutput;
    final items = OcrSvgBuilder.parseItems(text);

    if (items.isEmpty) {
      return const _ThinkingSkeleton();
    }

    return SingleChildScrollView(
      controller: _scrollController,
      padding: TranscriptionUiConstants.contentPadding,
      child: OcrSvgView(
        jsonl: text,
        parsedItems: items,
        showStreamingCursor: true,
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
