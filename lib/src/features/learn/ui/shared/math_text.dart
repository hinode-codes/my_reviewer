import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart'; // verify version on pub.dev

class MathText extends StatelessWidget {
  const MathText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow,
    this.allowBlockScroll = true,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool allowBlockScroll;

  static final RegExp mathPattern = RegExp(
    r'\\\$' // Escaped dollar sign
    r'|\$\$([\s\S]+?)\$\$' // Group 1: $$...$$
    r'|\\\[([\s\S]+?)\\\]' // Group 2: \[...\]
    r'|\\\(([\s\S]+?)\\\)' // Group 3: \(...\)
    r'|\$(?!\s)((?:\\\$|[^$\n])+?)(?<!\s)\$', // Group 4: $...$
  );

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);

    // Fast path for ordinary text options.
    if (!text.contains(r'$') && !text.contains(r'\')) {
      return Text(
        text,
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final segments = _tokenize(text);
    final hasBlock = segments.any((s) => s.kind == _SegmentKind.blockMath);
    final Widget content = hasBlock
        ? _buildWithBlocks(segments, effectiveStyle)
        : _buildInline(segments, effectiveStyle);

    return Semantics(label: text, child: content);
  }

  Widget _buildInline(List<_MathSegment> segments, TextStyle style) {
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final seg in segments)
            seg.kind == _SegmentKind.inlineMath
                ? WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: _buildMathWidget(
                        seg.value,
                        style: style,
                        display: false,
                      ),
                    ),
                  )
                : TextSpan(text: seg.value),
        ],
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }

  Widget _buildWithBlocks(List<_MathSegment> segments, TextStyle style) {
    final children = <Widget>[];
    final inlineBuffer = <_MathSegment>[];

    void flushInline() {
      if (inlineBuffer.isEmpty) return;
      final hasVisibleText = inlineBuffer.any((s) => s.value.trim().isNotEmpty);
      if (hasVisibleText) {
        children.add(_buildInline(List.of(inlineBuffer), style));
      }
      inlineBuffer.clear();
    }

    for (final seg in segments) {
      if (seg.kind == _SegmentKind.blockMath) {
        flushInline();
        children.add(
          allowBlockScroll
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _buildMathWidget(
                    seg.value,
                    style: style,
                    display: true,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: _buildMathWidget(
                      seg.value,
                      style: style,
                      display: true,
                    ),
                  ),
                ),
        );
      } else {
        inlineBuffer.add(seg);
      }
    }
    flushInline();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: switch (textAlign) {
        TextAlign.center => CrossAxisAlignment.center,
        TextAlign.end || TextAlign.right => CrossAxisAlignment.end,
        _ => CrossAxisAlignment.start,
      },
      children: children,
    );
  }

  Widget _buildMathWidget(
    String latex, {
    required TextStyle style,
    required bool display,
  }) {
    return Math.tex(
      latex.trim(),
      textStyle: style,
      mathStyle: display ? MathStyle.display : MathStyle.text,
      onErrorFallback: (err) {
        debugPrint('MathText parse error [$latex]: $err');
        return Text(display ? '\$\$$latex\$\$' : '\$$latex\$', style: style);
      },
    );
  }

  static List<_MathSegment> _tokenize(String input) {
    final result = <_MathSegment>[];
    var lastEnd = 0;

    for (final match in mathPattern.allMatches(input)) {
      if (match.start > lastEnd) {
        result.add(_MathSegment.plain(input.substring(lastEnd, match.start)));
      }

      if (match.group(0) == r'\$') {
        result.add(_MathSegment.plain(r'$'));
      } else if (match.group(1) case final blockDollar?) {
        result.add(_MathSegment.block(blockDollar));
      } else if (match.group(2) case final blockBracket?) {
        result.add(_MathSegment.block(blockBracket));
      } else if (match.group(3) case final inlineParen?) {
        result.add(_MathSegment.inline(inlineParen));
      } else if (match.group(4) case final inlineDollar?) {
        result.add(_MathSegment.inline(inlineDollar));
      }

      lastEnd = match.end;
    }

    if (lastEnd < input.length) {
      result.add(_MathSegment.plain(input.substring(lastEnd)));
    }
    return result;
  }
}

enum _SegmentKind { plain, inlineMath, blockMath }

class _MathSegment {
  const _MathSegment(this.kind, this.value);
  const _MathSegment.plain(String v) : this(_SegmentKind.plain, v);
  const _MathSegment.inline(String v) : this(_SegmentKind.inlineMath, v);
  const _MathSegment.block(String v) : this(_SegmentKind.blockMath, v);

  final _SegmentKind kind;
  final String value;
}
