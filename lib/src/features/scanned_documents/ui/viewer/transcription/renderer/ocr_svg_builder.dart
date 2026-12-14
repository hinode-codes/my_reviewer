import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class OcrSvgItem {
  const OcrSvgItem({
    required this.lineIndex,
    required this.ymin,
    required this.xmin,
    required this.ymax,
    required this.xmax,
    this.text,
    this.kind,
    this.highlighted = false,
    this.strikethrough = false,
    this.uncertain = false,
    this.color,
  });

  final int lineIndex;
  final double ymin;
  final double xmin;
  final double ymax;
  final double xmax;
  final String? text;
  final String? kind; // 'bracket' | 'underline' | 'circle'
  final bool highlighted;
  final bool strikethrough;
  final bool uncertain;
  final String? color; // 'red' | 'blue' | 'green' | 'pencil' | 'other'

  bool get isMark => kind != null && kind!.isNotEmpty;
  bool get hasIllegible => text != null && text!.contains('[illegible]');
}

class OcrSvgLaidOutText {
  const OcrSvgLaidOutText({
    required this.item,
    required this.fontSize,
    required this.baselineY,
    required this.boxWidth,
  });

  final OcrSvgItem item;

  /// Font size in `0..1000` viewBox width units.
  final double fontSize;

  /// Baseline Y in viewBox units (`0..viewHeight`).
  final double baselineY;

  /// Bounding box width in viewBox units (`xmax - xmin`).
  final double boxWidth;
}

class OcrSvgLayout {
  const OcrSvgLayout({
    required this.svgString,
    required this.viewWidth,
    required this.viewHeight,
    required this.textLayouts,
  });

  final String svgString;
  final double viewWidth;
  final double viewHeight;
  final List<OcrSvgLaidOutText> textLayouts;
}

class OcrSvgPalette {
  const OcrSvgPalette({
    required this.background,
    required this.defaultInk,
    required this.red,
    required this.blue,
    required this.green,
    required this.pencil,
    required this.other,
    required this.highlight,
    required this.highlightOpacity,
    required this.illegibleBadge,
  });

  factory OcrSvgPalette.fromTheme(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    return OcrSvgPalette(
      background: _toHex(theme.colorScheme.surface),
      defaultInk: _toHex(theme.colorScheme.onSurface),
      red: isDark ? '#EF5350' : '#C62828',
      blue: isDark ? '#42A5F5' : '#1565C0',
      green: isDark ? '#66BB6A' : '#2E7D32',
      pencil: isDark ? '#BDBDBD' : '#616161',
      other: isDark ? '#BA68C8' : '#6A1B9A',
      highlight: isDark ? '#FBC02D' : '#FFF176',
      highlightOpacity: isDark ? 0.28 : 0.50,
      illegibleBadge: _toHex(theme.colorScheme.error),
    );
  }

  final String background;
  final String defaultInk;
  final String red;
  final String blue;
  final String green;
  final String pencil;
  final String other;
  final String highlight;
  final double highlightOpacity;
  final String illegibleBadge;

  String resolveInk(String? colorName) => switch (colorName) {
    'red' => red,
    'blue' => blue,
    'green' => green,
    'pencil' => pencil,
    'other' => other,
    _ => defaultInk,
  };

  static String _toHex(Color c) {
    final rgb = c.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0')}';
  }
}

class OcrSvgBuilder {
  const OcrSvgBuilder._();

  static const double viewWidth = 1000.0;

  static final RegExp _invalidXmlChars = RegExp(
    r'[\x00-\x08\x0B\x0C\x0E-\x1F\uFFFE\uFFFF]',
  );

  static List<OcrSvgItem> parseItems(String jsonl) {
    if (jsonl.isEmpty) return const [];

    final items = <OcrSvgItem>[];
    final lines = const LineSplitter().convert(jsonl);

    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i].trim();
      if (raw.isEmpty) continue;

      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map<String, dynamic>) continue;

        final box = decoded['b'];
        if (box is! List || box.length != 4) continue;

        final yA = (box[0] as num).toDouble().clamp(0.0, 1000.0);
        final xA = (box[1] as num).toDouble().clamp(0.0, 1000.0);
        final yB = (box[2] as num).toDouble().clamp(0.0, 1000.0);
        final xB = (box[3] as num).toDouble().clamp(0.0, 1000.0);

        items.add(
          OcrSvgItem(
            lineIndex: i,
            ymin: math.min(yA, yB),
            xmin: math.min(xA, xB),
            ymax: math.max(yA, yB),
            xmax: math.max(xA, xB),
            text: decoded['t'] as String?,
            kind: decoded['k'] as String?,
            highlighted: decoded['h'] == 1,
            strikethrough: decoded['s'] == 1,
            uncertain: decoded['u'] == 1,
            color: decoded['c'] as String?,
          ),
        );
      } catch (_) {
        // Incomplete JSON object at the tail of an active stream—skip it.
      }
    }

    return items;
  }

  static String buildSvg({
    required List<OcrSvgItem> items,
    required OcrSvgPalette palette,
    double aspectRatio = 0.75,
    bool includeBackground = true,
  }) => buildLayout(
    items: items,
    palette: palette,
    aspectRatio: aspectRatio,
    includeBackground: includeBackground,
  ).svgString;

  static OcrSvgLayout buildLayout({
    required List<OcrSvgItem> items,
    required OcrSvgPalette palette,
    double aspectRatio = 0.75,
    bool includeBackground = true,
  }) {
    final safeAspect = (aspectRatio.isFinite && aspectRatio > 0)
        ? aspectRatio
        : 0.75;
    final viewHeight = viewWidth / safeAspect;
    final yScale = viewHeight / 1000.0;
    final wStr = viewWidth.toStringAsFixed(0);
    final hStr = viewHeight.toStringAsFixed(1);

    final out = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln(
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'width="$wStr" height="$hStr" viewBox="0 0 $wStr $hStr">',
      );

    if (includeBackground) {
      out.writeln(
        '<rect width="100%" height="100%" fill="${palette.background}"/>',
      );
    }

    // 1. Highlights behind ink
    for (final item in items) {
      if (!item.highlighted) continue;
      final x = item.xmin;
      final y = item.ymin * yScale;
      final w = math.max(2.0, item.xmax - item.xmin);
      final h = math.max(2.0, (item.ymax - item.ymin) * yScale);

      out.writeln(
        '<rect x="${_f(x)}" y="${_f(y)}" width="${_f(w)}" height="${_f(h)}" '
        'rx="4" fill="${palette.highlight}" '
        'fill-opacity="${palette.highlightOpacity}"/>',
      );
    }

    // 2. Drawn marks (brackets, underlines, circles)
    for (final item in items) {
      if (!item.isMark) continue;
      final ink = palette.resolveInk(item.color);
      final x1 = item.xmin;
      final x2 = item.xmax;
      final y1 = item.ymin * yScale;
      final y2 = item.ymax * yScale;
      final w = math.max(2.0, x2 - x1);
      final h = math.max(2.0, y2 - y1);

      switch (item.kind) {
        case 'underline':
          final midY = (y1 + y2) / 2;
          final strokeW = h.clamp(1.8, 5.0);
          out.writeln(
            '<line x1="${_f(x1)}" y1="${_f(midY)}" x2="${_f(x2)}" y2="${_f(midY)}" '
            'stroke="$ink" stroke-width="${_f(strokeW)}" stroke-linecap="round"/>',
          );
        case 'circle':
          final rx = math.min(w, h) * 0.35;
          out.writeln(
            '<rect x="${_f(x1)}" y="${_f(y1)}" width="${_f(w)}" height="${_f(h)}" '
            'rx="${_f(rx)}" fill="none" stroke="$ink" stroke-width="2.4"/>',
          );
        case 'bracket':
          final midX = (x1 + x2) / 2;
          final curve = math.min(12.0, h * 0.15);
          out.writeln(
            '<path d="M ${_f(x1)} ${_f(y1)} '
            'Q ${_f(midX)} ${_f(y1)} ${_f(midX)} ${_f(y1 + curve)} '
            'L ${_f(midX)} ${_f(y2 - curve)} '
            'Q ${_f(midX)} ${_f(y2)} ${_f(x1)} ${_f(y2)}" '
            'fill="none" stroke="$ink" stroke-width="2.5" stroke-linecap="round"/>',
          );
      }
    }

    // 3. Compute page median line height so normal handwriting lines stay
    // consistent in size despite ascender/descender bounding-box jitter.
    final textItems = items
        .where((e) => e.text != null && e.text!.trim().isNotEmpty)
        .toList(growable: false);

    final rawHeights = [
      for (final item in textItems)
        math.max(4.0, (item.ymax - item.ymin) * yScale),
    ]..sort();

    final medianH = rawHeights.isEmpty
        ? 24.0
        : rawHeights[rawHeights.length ~/ 2];

    final draftLayouts = <_DraftTextLayout>[];
    for (final item in textItems) {
      final text = item.text!.trim();
      final y1 = item.ymin * yScale;
      final y2 = item.ymax * yScale;
      final rawH = math.max(4.0, y2 - y1);
      final w = math.max(4.0, item.xmax - item.xmin);

      final effectiveH = (rawH >= medianH * 0.65 && rawH <= medianH * 1.45)
          ? rawH.clamp(medianH * 0.88, medianH * 1.12)
          : rawH;

      final heightBound = effectiveH * 0.76;
      final widthEm = _estimateWidthEm(text);
      final estimatedWidth = widthEm * heightBound;
      final overflowsWidth = estimatedWidth > w;
      final fontSize = overflowsWidth
          ? (w / widthEm).clamp(3.0, heightBound)
          : heightBound.clamp(3.0, 72.0);

      final baselineY = y2 - (effectiveH * 0.20);

      draftLayouts.add(
        _DraftTextLayout(
          item: item,
          text: text,
          y1: y1,
          y2: y2,
          boxWidth: w,
          fontSize: fontSize,
          baselineY: baselineY,
          constrainWidth: overflowsWidth,
        ),
      );
    }

    // 4. Snap segments on the same handwritten line onto one shared baseline.
    final sortedByBaseline = [...draftLayouts]
      ..sort((a, b) => a.baselineY.compareTo(b.baselineY));
    final snapThreshold = medianH * 0.32;

    var clusterStart = 0;
    while (clusterStart < sortedByBaseline.length) {
      final anchorY = sortedByBaseline[clusterStart].baselineY;
      var clusterEnd = clusterStart + 1;
      var sumY = anchorY;

      while (clusterEnd < sortedByBaseline.length &&
          (sortedByBaseline[clusterEnd].baselineY - anchorY).abs() <=
              snapThreshold) {
        sumY += sortedByBaseline[clusterEnd].baselineY;
        clusterEnd++;
      }

      final sharedBaseline = sumY / (clusterEnd - clusterStart);
      for (var i = clusterStart; i < clusterEnd; i++) {
        sortedByBaseline[i].baselineY = sharedBaseline;
      }
      clusterStart = clusterEnd;
    }

    // 5. Render text in original document order.
    final textLayouts = <OcrSvgLaidOutText>[];
    for (final entry in draftLayouts) {
      final item = entry.item;
      final ink = item.hasIllegible
          ? palette.illegibleBadge
          : palette.resolveInk(item.color);

      final textLengthAttr = entry.constrainWidth
          ? ' textLength="${_f(entry.boxWidth)}" lengthAdjust="spacingAndGlyphs"'
          : '';

      out.writeln(
        '<text x="${_f(item.xmin)}" y="${_f(entry.baselineY)}" '
        'fill="$ink" font-size="${_f(entry.fontSize)}" '
        'font-family="sans-serif"$textLengthAttr'
        '${item.hasIllegible ? ' font-style="italic"' : ''}>'
        '${_escapeXml(entry.text)}</text>',
      );

      if (item.uncertain) {
        out.writeln(
          '<line x1="${_f(item.xmin)}" y1="${_f(entry.y2)}" '
          'x2="${_f(item.xmax)}" y2="${_f(entry.y2)}" '
          'stroke="$ink" stroke-width="1.5" stroke-dasharray="4 3" opacity="0.75"/>',
        );
      }

      if (item.strikethrough) {
        final midY = (entry.y1 + entry.y2) / 2;
        out.writeln(
          '<line x1="${_f(item.xmin)}" y1="${_f(midY)}" '
          'x2="${_f(item.xmax)}" y2="${_f(midY)}" '
          'stroke="$ink" stroke-width="2.2" stroke-linecap="round"/>',
        );
      }

      textLayouts.add(
        OcrSvgLaidOutText(
          item: item,
          fontSize: entry.fontSize,
          baselineY: entry.baselineY,
          boxWidth: entry.boxWidth,
        ),
      );
    }

    out.writeln('</svg>');

    return OcrSvgLayout(
      svgString: out.toString(),
      viewWidth: viewWidth,
      viewHeight: viewHeight,
      textLayouts: textLayouts,
    );
  }

  static double _estimateWidthEm(String text) {
    var units = 0.0;
    for (final rune in text.runes) {
      if (rune == 32) {
        units += 0.28;
      } else if (rune == 105 ||
          rune == 108 ||
          rune == 73 ||
          rune == 49 ||
          rune == 46 ||
          rune == 44 ||
          rune == 58 ||
          rune == 59 ||
          rune == 39 ||
          rune == 124 ||
          rune == 33) {
        units += 0.32;
      } else if (rune == 87 ||
          rune == 77 ||
          rune == 119 ||
          rune == 109 ||
          rune == 64 ||
          rune == 37) {
        units += 0.84;
      } else if (rune >= 65 && rune <= 90) {
        units += 0.68;
      } else {
        units += 0.56;
      }
    }
    return math.max(0.5, units);
  }

  static String extractOverlayText(String jsonl) {
    final items = parseItems(jsonl)
        .where((e) => e.text != null && e.text!.trim().isNotEmpty)
        .toList(growable: false);
    if (items.isEmpty) return '';

    final lines = <String>[];
    final currentLine = <String>[items.first.text!.trim()];
    var lineTop = items.first.ymin;
    var lineBottom = items.first.ymax;

    for (var i = 1; i < items.length; i++) {
      final item = items[i];
      final text = item.text!.trim();
      final itemMidY = (item.ymin + item.ymax) / 2;
      final lineHeight = math.max(1.0, lineBottom - lineTop);

      if (itemMidY >= lineTop - lineHeight * 0.25 &&
          itemMidY <= lineBottom + lineHeight * 0.25) {
        currentLine.add(text);
        lineTop = math.min(lineTop, item.ymin);
        lineBottom = math.max(lineBottom, item.ymax);
      } else {
        lines.add(currentLine.join(' '));
        currentLine
          ..clear()
          ..add(text);
        lineTop = item.ymin;
        lineBottom = item.ymax;
      }
    }

    lines.add(currentLine.join(' '));
    return lines.join('\n');
  }

  static String extractPlainText(String jsonl) {
    final items = parseItems(jsonl);
    return items
        .map((e) => e.text)
        .whereType<String>()
        .where((t) => t.isNotEmpty)
        .join(' ');
  }

  static ({String before, String after})? contextAroundLine(
    String jsonl,
    int lineIndex,
  ) {
    final items = parseItems(jsonl);
    final idx = items.indexWhere((e) => e.lineIndex == lineIndex);
    if (idx < 0) return null;

    final current = items[idx].text ?? '';
    final markerPos = current.indexOf('[illegible]');
    if (markerPos < 0) return null;

    final prevText = idx > 0 ? (items[idx - 1].text ?? '') : '';
    final nextText = idx + 1 < items.length ? (items[idx + 1].text ?? '') : '';

    final lineBefore = current.substring(0, markerPos);
    final lineAfter = current.substring(markerPos + '[illegible]'.length);

    return (
      before: [
        if (prevText.isNotEmpty) prevText,
        lineBefore,
      ].join(' ').trimLeft(),
      after: [
        lineAfter,
        if (nextText.isNotEmpty) nextText,
      ].join(' ').trimRight(),
    );
  }

  static String replaceIllegibleAtLine(
    String jsonl,
    int lineIndex,
    String replacement,
  ) {
    final lines = const LineSplitter().convert(jsonl);
    if (lineIndex < 0 || lineIndex >= lines.length) return jsonl;

    final raw = lines[lineIndex].trim();
    if (raw.isEmpty) return jsonl;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return jsonl;

      final currentText = decoded['t'];
      if (currentText is! String || !currentText.contains('[illegible]')) {
        return jsonl;
      }

      decoded['t'] = currentText.replaceFirst('[illegible]', replacement);
      lines[lineIndex] = jsonEncode(decoded);
      return lines.join('\n');
    } catch (_) {
      return jsonl;
    }
  }

  static String _f(double v) => v.toStringAsFixed(1);

  static String _escapeXml(String input) => input
      .replaceAll(_invalidXmlChars, '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}

class _DraftTextLayout {
  _DraftTextLayout({
    required this.item,
    required this.text,
    required this.y1,
    required this.y2,
    required this.boxWidth,
    required this.fontSize,
    required this.baselineY,
    required this.constrainWidth,
  });

  final OcrSvgItem item;
  final String text;
  final double y1;
  final double y2;
  final double boxWidth;
  final double fontSize;
  double baselineY;
  final bool constrainWidth;
}
