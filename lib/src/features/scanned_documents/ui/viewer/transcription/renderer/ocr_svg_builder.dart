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
  final String? kind; // 'bracket' | 'underline' | 'circle' | 'rule'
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
    required this.x,
    required this.fontSize,
    required this.baselineY,
    required this.boxWidth,
  });

  final OcrSvgItem item;

  /// Left edge in viewBox units, after alignment snapping.
  final double x;

  /// Font size in `0..1000` viewBox width units.
  final double fontSize;

  /// Baseline Y in viewBox units.
  final double baselineY;

  /// Bounding box width in viewBox units (right edge minus [x]).
  final double boxWidth;
}

class OcrSvgLayout {
  const OcrSvgLayout({
    required this.svgString,
    required this.viewMinX,
    required this.viewMinY,
    required this.viewWidth,
    required this.viewHeight,
    required this.yScale,
    required this.aspectRatio,
    required this.textLayouts,
  });

  final String svgString;
  final double viewMinX;
  final double viewMinY;
  final double viewWidth;
  final double viewHeight;
  final double yScale;
  final double aspectRatio;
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
      highlightOpacity: isDark ? 0.28 : 0.45,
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

  static const double _fullWidth = 1000.0;

  /// Padding around the ink bounding box in `0..1000` normalized units.
  static const double _cropPadding = 16.0;

  /// Lines whose left edges are within this many units (of 1000) are treated
  /// as one left-aligned column.
  static const double _leftSnapThreshold = 22.0;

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
    bool cropToContent = true,
  }) => buildLayout(
    items: items,
    palette: palette,
    aspectRatio: aspectRatio,
    includeBackground: includeBackground,
    cropToContent: cropToContent,
  ).svgString;

  static OcrSvgLayout buildLayout({
    required List<OcrSvgItem> items,
    required OcrSvgPalette palette,
    double aspectRatio = 0.75,
    bool includeBackground = true,
    bool cropToContent = true,
  }) {
    final safeAspect = (aspectRatio.isFinite && aspectRatio > 0)
        ? aspectRatio
        : 0.75;
    final fullHeight = _fullWidth / safeAspect;
    final yScale = fullHeight / 1000.0;

    // 1. Compute the tight ink bounding box across all items + padding.
    var cropMinX = 0.0;
    var cropMinY = 0.0;
    var cropMaxX = 1000.0;
    var cropMaxY = 1000.0;

    if (cropToContent && items.isNotEmpty) {
      var minX = double.infinity;
      var minY = double.infinity;
      var maxX = double.negativeInfinity;
      var maxY = double.negativeInfinity;

      for (final item in items) {
        if (item.xmin < minX) minX = item.xmin;
        if (item.ymin < minY) minY = item.ymin;
        if (item.xmax > maxX) maxX = item.xmax;
        if (item.ymax > maxY) maxY = item.ymax;
      }

      if (minX.isFinite && maxX > minX && minY.isFinite && maxY > minY) {
        cropMinX = (minX - _cropPadding).clamp(0.0, 1000.0);
        cropMaxX = (maxX + _cropPadding).clamp(0.0, 1000.0);
        cropMinY = (minY - _cropPadding).clamp(0.0, 1000.0);
        cropMaxY = (maxY + _cropPadding).clamp(0.0, 1000.0);
      }
    }

    final xSpan = math.max(10.0, cropMaxX - cropMinX);
    final ySpan = math.max(10.0, cropMaxY - cropMinY);
    final croppedAspect = (xSpan / ySpan) * safeAspect;

    final viewMinX = cropMinX;
    final viewMinY = cropMinY * yScale;
    final viewWidth = xSpan;
    final viewHeight = ySpan * yScale;

    // 2. Compute page median line height and draft text layouts.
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
          estimatedWidthEm: widthEm,
        ),
      );
    }

    // 3. Snap segments on the same handwritten line onto one shared baseline.
    final sortedByBaseline = [...draftLayouts]
      ..sort((a, b) => a.baselineY.compareTo(b.baselineY));
    final snapThreshold = medianH * 0.32;

    final rows = <List<_DraftTextLayout>>[];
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
      final row = <_DraftTextLayout>[];
      for (var i = clusterStart; i < clusterEnd; i++) {
        sortedByBaseline[i].baselineY = sharedBaseline;
        row.add(sortedByBaseline[i]);
      }
      row.sort((a, b) => a.x.compareTo(b.x));
      rows.add(row);
      clusterStart = clusterEnd;
    }

    // 4. Snap left edges of aligned columns (paragraphs, lists, table cells).
    final sortedByX = [...draftLayouts]..sort((a, b) => a.x.compareTo(b.x));
    var groupStart = 0;
    while (groupStart < sortedByX.length) {
      final anchorX = sortedByX[groupStart].x;
      var groupEnd = groupStart + 1;

      while (groupEnd < sortedByX.length &&
          sortedByX[groupEnd].x - anchorX <= _leftSnapThreshold) {
        groupEnd++;
      }

      if (groupEnd - groupStart > 1) {
        final sharedX = sortedByX[groupStart + (groupEnd - groupStart) ~/ 2].x;
        for (var i = groupStart; i < groupEnd; i++) {
          final entry = sortedByX[i];
          entry.x = sharedX;
          entry.boxWidth = math.max(4.0, entry.item.xmax - sharedX);
        }
      }

      groupStart = groupEnd;
    }

    // 5. Align borderless multi-column tables and synthesize a header rule if
    //    no explicit horizontal rule already separates the table header.
    final syntheticRules = _alignTablesAndSynthesizeHeaderRules(
      rows: rows,
      existingItems: items,
      yScale: yScale,
      medianH: medianH,
    );

    // 6. Prevent horizontal collisions between adjacent segments on the same row.
    for (final row in rows) {
      row.sort((a, b) => a.x.compareTo(b.x));
      for (var i = 1; i < row.length; i++) {
        final prev = row[i - 1];
        final curr = row[i];
        final prevRight = prev.x + prev.renderedWidth;
        if (curr.x < prevRight + 4.0) {
          final maxRight = math.max(curr.item.xmax, prevRight + 12.0);
          curr.x = prevRight + 4.0;
          curr.boxWidth = math.max(4.0, maxRight - curr.x);
          if (curr.estimatedWidthEm * curr.fontSize > curr.boxWidth) {
            curr.constrainWidth = true;
          }
        }
      }
    }

    // 7. Emit SVG: background -> clamped highlights -> marks -> text.
    final out = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln(
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'width="${_f(viewWidth)}" height="${_f(viewHeight)}" '
        'viewBox="${_f(viewMinX)} ${_f(viewMinY)} ${_f(viewWidth)} ${_f(viewHeight)}">',
      );

    if (includeBackground) {
      out.writeln(
        '<rect x="${_f(viewMinX)}" y="${_f(viewMinY)}" '
        'width="${_f(viewWidth)}" height="${_f(viewHeight)}" '
        'fill="${palette.background}"/>',
      );
    }

    // Highlights clamped to the actual laid-out text bounds so loose OCR boxes
    // never flood empty space.
    for (final entry in draftLayouts) {
      if (!entry.item.highlighted) continue;
      final renderedW = entry.renderedWidth;
      final h = entry.fontSize * 1.12;
      final y = entry.baselineY - entry.fontSize * 0.86;

      out.writeln(
        '<rect x="${_f(math.max(viewMinX, entry.x - 3.0))}" y="${_f(y)}" '
        'width="${_f(math.max(4.0, renderedW + 6.0))}" height="${_f(math.max(4.0, h))}" '
        'rx="4" fill="${palette.highlight}" '
        'fill-opacity="${palette.highlightOpacity}"/>',
      );
    }

    // Drawn marks + synthesized table header rules
    for (final item in [...items, ...syntheticRules]) {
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
          final strokeW = h.clamp(1.8, 4.5);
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
        case 'rule':
          final isHorizontal = w >= h;
          final strokeW = (isHorizontal ? h : w).clamp(1.2, 3.0);

          if (isHorizontal) {
            final midY = (y1 + y2) / 2;
            out.writeln(
              '<line x1="${_f(x1)}" y1="${_f(midY)}" x2="${_f(x2)}" y2="${_f(midY)}" '
              'stroke="$ink" stroke-width="${_f(strokeW)}" stroke-linecap="round"/>',
            );
          } else {
            final midX = (x1 + x2) / 2;
            out.writeln(
              '<line x1="${_f(midX)}" y1="${_f(y1)}" x2="${_f(midX)}" y2="${_f(y2)}" '
              'stroke="$ink" stroke-width="${_f(strokeW)}" stroke-linecap="round"/>',
            );
          }
      }
    }

    // Text in original document order (no dashed underline on `uncertain` so
    // it cannot be mistaken for a document underline).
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
        '<text x="${_f(entry.x)}" y="${_f(entry.baselineY)}" '
        'fill="$ink" font-size="${_f(entry.fontSize)}" '
        'font-family="sans-serif"$textLengthAttr'
        '${item.hasIllegible ? ' font-style="italic"' : ''}>'
        '${_escapeXml(entry.text)}</text>',
      );

      if (item.strikethrough) {
        final midY = (entry.y1 + entry.y2) / 2;
        out.writeln(
          '<line x1="${_f(entry.x)}" y1="${_f(midY)}" '
          'x2="${_f(item.xmax)}" y2="${_f(midY)}" '
          'stroke="$ink" stroke-width="2.2" stroke-linecap="round"/>',
        );
      }

      textLayouts.add(
        OcrSvgLaidOutText(
          item: item,
          x: entry.x,
          fontSize: entry.fontSize,
          baselineY: entry.baselineY,
          boxWidth: entry.boxWidth,
        ),
      );
    }

    out.writeln('</svg>');

    return OcrSvgLayout(
      svgString: out.toString(),
      viewMinX: viewMinX,
      viewMinY: viewMinY,
      viewWidth: viewWidth,
      viewHeight: viewHeight,
      yScale: yScale,
      aspectRatio: croppedAspect,
      textLayouts: textLayouts,
    );
  }

  /// Detects contiguous multi-column table regions (including borderless tables),
  /// ignores section banner rows that bridge across columns, snaps cells in each
  /// column (including centered headers) to the column's left edge, and emits a
  /// horizontal header rule if missing.
  static List<OcrSvgItem> _alignTablesAndSynthesizeHeaderRules({
    required List<List<_DraftTextLayout>> rows,
    required List<OcrSvgItem> existingItems,
    required double yScale,
    required double medianH,
  }) {
    final synthetic = <OcrSvgItem>[];
    const minColGap = 35.0;

    bool isMultiColumnRow(List<_DraftTextLayout> row) {
      if (row.length < 2) return false;
      for (var i = 1; i < row.length; i++) {
        if (row[i].x - row[i - 1].item.xmax >= minColGap) {
          return true;
        }
      }
      return false;
    }

    var r = 0;
    while (r < rows.length) {
      if (!isMultiColumnRow(rows[r])) {
        r++;
        continue;
      }

      final blockStart = r;
      var blockEnd = r + 1;
      while (blockEnd < rows.length) {
        final prevBottom = rows[blockEnd - 1].map((e) => e.y2).reduce(math.max);
        final nextTop = rows[blockEnd].map((e) => e.y1).reduce(math.min);
        if (nextTop - prevBottom > medianH * 2.4) break;
        if (!isMultiColumnRow(rows[blockEnd]) && rows[blockEnd].length > 1) {
          break;
        }
        blockEnd++;
      }

      final tableRows = rows.sublist(blockStart, blockEnd);
      if (tableRows.where(isMultiColumnRow).length >= 2) {
        // Build column horizontal bands from body rows first (rows after row 0)
        // so a centered section banner at row 0 cannot skew column boundaries.
        final seedRows = tableRows.length > 2
            ? tableRows.sublist(1)
            : tableRows;
        final seedCells = [for (final row in seedRows) ...row]
          ..sort((a, b) => a.x.compareTo(b.x));

        final columns = <List<_DraftTextLayout>>[];
        for (final cell in seedCells) {
          List<_DraftTextLayout>? matchedCol;
          for (final col in columns) {
            final colMinX = col.map((c) => c.x).reduce(math.min);
            final colMaxX = col.map((c) => c.item.xmax).reduce(math.max);
            final cellCenter = (cell.x + cell.item.xmax) / 2;
            final insideBand =
                cellCenter >= colMinX - 15.0 && cellCenter <= colMaxX + 15.0;
            final leftAligned = (cell.x - colMinX).abs() <= 35.0;
            if (insideBand || leftAligned) {
              matchedCol = col;
              break;
            }
          }
          if (matchedCol != null) {
            matchedCol.add(cell);
          } else {
            columns.add([cell]);
          }
        }

        // Only keep real columns that contain at least 2 cells.
        final validCols = columns.where((c) => c.length >= 2).toList();
        if (validCols.length >= 2) {
          // Check whether row 0's cells each fit cleanly into a distinct
          // column (column headers) vs. bridging across columns (section banner).
          var headerRowIdx = 0;
          if (tableRows.length > 2) {
            final firstRow = tableRows.first;
            final matchedColIndices = <int>{};
            var allFitCleanly = true;

            for (final cell in firstRow) {
              final cellCenter = (cell.x + cell.item.xmax) / 2;
              var matchCount = 0;
              var matchedIdx = -1;
              for (var cIdx = 0; cIdx < validCols.length; cIdx++) {
                final colMinX = validCols[cIdx]
                    .map((c) => c.x)
                    .reduce(math.min);
                final colMaxX = validCols[cIdx]
                    .map((c) => c.item.xmax)
                    .reduce(math.max);
                final overlaps = cell.x <= colMaxX && cell.item.xmax >= colMinX;
                final centerInBand =
                    cellCenter >= colMinX - 20.0 &&
                    cellCenter <= colMaxX + 20.0;
                if (overlaps && centerInBand) {
                  matchCount++;
                  matchedIdx = cIdx;
                }
              }
              if (matchCount == 1) {
                matchedColIndices.add(matchedIdx);
              } else {
                allFitCleanly = false;
                break;
              }
            }

            if (allFitCleanly && matchedColIndices.length >= 2) {
              for (final cell in firstRow) {
                final cellCenter = (cell.x + cell.item.xmax) / 2;
                for (final col in validCols) {
                  final colMinX = col.map((c) => c.x).reduce(math.min);
                  final colMaxX = col.map((c) => c.item.xmax).reduce(math.max);
                  if (cellCenter >= colMinX - 20.0 &&
                      cellCenter <= colMaxX + 20.0) {
                    col.add(cell);
                    break;
                  }
                }
              }
            } else {
              // Row 0 is a section banner above the table; row 1 is the header.
              headerRowIdx = 1;
            }
          }

          // Snap every cell in each column (including centered headers) to the
          // left-biased median (25th percentile) so body left edges win over
          // indented/centered headers.
          for (final col in validCols) {
            final sortedXs = [for (final c in col) c.x]..sort();
            final targetX = sortedXs[sortedXs.length ~/ 4];
            for (final c in col) {
              c.x = targetX;
              c.boxWidth = math.max(4.0, c.item.xmax - targetX);
            }
          }

          // Draw a horizontal header separator beneath the column-header row
          // if none already exists.
          if (headerRowIdx + 1 < tableRows.length) {
            final headerRow = tableRows[headerRowIdx];
            final nextRow = tableRows[headerRowIdx + 1];
            final headerBottomY = headerRow.map((c) => c.y2).reduce(math.max);
            final nextTopY = nextRow.map((c) => c.y1).reduce(math.min);
            final ruleY = ((headerBottomY + nextTopY) / 2) / yScale;

            final tableCells = [for (final col in validCols) ...col];
            final tableMinX = tableCells.map((c) => c.x).reduce(math.min);
            final tableMaxX = tableCells
                .map((c) => c.item.xmax)
                .reduce(math.max);

            final hasExistingRule = existingItems.any(
              (it) =>
                  it.kind == 'rule' &&
                  (it.xmax - it.xmin) > (it.ymax - it.ymin) &&
                  (it.ymin - ruleY).abs() <= (medianH / yScale),
            );

            if (!hasExistingRule) {
              synthetic.add(
                OcrSvgItem(
                  lineIndex: -1,
                  ymin: ruleY - 0.8,
                  xmin: tableMinX,
                  ymax: ruleY + 0.8,
                  xmax: tableMaxX,
                  kind: 'rule',
                ),
              );
            }
          }
        }
      }

      r = blockEnd;
    }

    return synthetic;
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
    required this.estimatedWidthEm,
  }) : x = item.xmin;

  final OcrSvgItem item;
  final String text;
  final double y1;
  final double y2;
  final double fontSize;
  final double estimatedWidthEm;

  bool constrainWidth;
  double x;
  double boxWidth;
  double baselineY;

  double get renderedWidth => constrainWidth
      ? boxWidth
      : math.min(boxWidth, estimatedWidthEm * fontSize + 6.0);
}
