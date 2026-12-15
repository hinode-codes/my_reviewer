import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/streaming_cursor.dart';

import 'ocr_svg_builder.dart';

class OcrSvgView extends StatelessWidget {
  const OcrSvgView({
    super.key,
    required this.jsonl,
    this.parsedItems,
    this.aspectRatio = 0.75,
    this.muted = false,
    this.selectable = true,
    this.showStreamingCursor = false,
    this.onIllegibleTap,
  });

  final String jsonl;
  final List<OcrSvgItem>? parsedItems;

  /// Actual width / height ratio of the scanned image.
  final double aspectRatio;

  final bool muted;
  final bool selectable;
  final bool showStreamingCursor;
  final ValueChanged<int>? onIllegibleTap;

  @override
  Widget build(BuildContext context) {
    final items = parsedItems ?? OcrSvgBuilder.parseItems(jsonl);
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final safeAspect = aspectRatio > 0 ? aspectRatio : 0.75;
    final palette = OcrSvgPalette.fromTheme(Theme.of(context));
    final layout = OcrSvgBuilder.buildLayout(
      items: items,
      palette: palette,
      aspectRatio: safeAspect,
      includeBackground: false,
      cropToContent: true,
    );

    final layoutByLine = {
      for (final entry in layout.textLayouts) entry.item.lineIndex: entry,
    };

    final illegibleItems = onIllegibleTap == null
        ? const <OcrSvgItem>[]
        : items.where((item) => item.hasIllegible).toList(growable: false);

    final lastItem = showStreamingCursor ? items.last : null;
    final lastLaidOut = lastItem != null
        ? layoutByLine[lastItem.lineIndex]
        : null;
    final enableSelection = selectable && !showStreamingCursor;

    Widget content = AspectRatio(
      aspectRatio: layout.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final scale = width / layout.viewWidth;

          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              // 1. Visual vector rendering (cropped viewBox)
              SvgPicture.string(layout.svgString, fit: BoxFit.fill),

              // 2. Baseline-locked selectable text layer aligned 1:1 with SVG glyphs
              if (enableSelection)
                for (final entry in layout.textLayouts)
                  _selectableTextSlot(entry, layout, scale),

              // 3. Interactive [illegible] hitboxes (excluded from text selection)
              for (final item in illegibleItems)
                _illegibleHitbox(
                  context,
                  item: item,
                  laidOut: layoutByLine[item.lineIndex],
                  layout: layout,
                  scale: scale,
                ),

              // 4. Streaming cursor
              if (lastItem != null)
                Positioned(
                  left: math.min(
                    ((lastLaidOut != null
                                ? lastLaidOut.x + lastLaidOut.boxWidth
                                : lastItem.xmax) -
                            layout.viewMinX) *
                        scale +
                        2,
                    width - 4,
                  ),
                  top:
                      ((lastLaidOut != null
                                  ? lastLaidOut.baselineY -
                                        lastLaidOut.fontSize * 0.84
                                  : lastItem.ymin * layout.yScale) -
                              layout.viewMinY) *
                          scale,
                  child: SelectionContainer.disabled(
                    child: StreamingCursor(
                      height: math.max(
                        12.0,
                        (lastLaidOut != null
                                ? lastLaidOut.fontSize * 1.12
                                : (lastItem.ymax - lastItem.ymin) *
                                      layout.yScale) *
                            scale,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );

    if (enableSelection) {
      content = SelectionArea(child: content);
    }

    if (muted) {
      content = Opacity(opacity: 0.6, child: content);
    }

    return content;
  }

  Widget _selectableTextSlot(
    OcrSvgLaidOutText entry,
    OcrSvgLayout layout,
    double scale,
  ) {
    final fontPx = math.max(4.0, entry.fontSize * scale);
    final baselineOffsetPx = fontPx * 0.80;
    final leftPx = (entry.x - layout.viewMinX) * scale;
    final baselinePy = (entry.baselineY - layout.viewMinY) * scale;

    Widget textWidget = Text(
      entry.item.text!.trim(),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      style: TextStyle(
        fontFamily: 'sans-serif',
        fontSize: fontPx,
        height: 1.0,
        color: const Color(0x01000000),
      ),
    );

    if (entry.constrainWidth) {
      textWidget = SizedBox(
        width: math.max(4.0, entry.boxWidth * scale),
        child: FittedBox(
          fit: BoxFit.fill,
          alignment: Alignment.centerLeft,
          child: textWidget,
        ),
      );
    }

    return Positioned(
      left: leftPx,
      top: baselinePy - baselineOffsetPx,
      child: Baseline(
        baseline: baselineOffsetPx,
        baselineType: TextBaseline.alphabetic,
        child: textWidget,
      ),
    );
  }

  Widget _illegibleHitbox(
    BuildContext context, {
    required OcrSvgItem item,
    required OcrSvgLaidOutText? laidOut,
    required OcrSvgLayout layout,
    required double scale,
  }) {
    final left = laidOut?.x ?? item.xmin;
    final topY = laidOut != null
        ? (laidOut.baselineY - laidOut.fontSize * 0.85)
        : item.ymin * layout.yScale;
    final boxW = laidOut?.boxWidth ?? math.max(0.0, item.xmax - left);
    final boxH = laidOut != null
        ? laidOut.fontSize * 1.15
        : (item.ymax - item.ymin) * layout.yScale;

    return Positioned(
      left: (left - layout.viewMinX) * scale,
      top: (topY - layout.viewMinY) * scale,
      width: boxW * scale,
      height: boxH * scale,
      child: SelectionContainer.disabled(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onIllegibleTap!(item.lineIndex),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: Theme.of(context).colorScheme.error
                    .withValues(alpha: 0.45),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
