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
    this.size,
    this.continuation = false,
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
  final String? size; // 'lg' | 'sm' | null (normal)
  final bool continuation;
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
    required this.hitLeft,
    required this.hitTop,
    required this.hitRight,
    required this.hitBottom,
  });

  final OcrSvgItem item;

  /// Left edge in viewBox units, after alignment snapping.
  final double x;

  /// Font size in `0..1000` viewBox width units.
  final double fontSize;

  /// Baseline Y in viewBox units.
  final double baselineY;

  /// Rendered text width in viewBox units.
  final double boxWidth;

  /// Non-overlapping selection/touch bounds in viewBox units.
  final double hitLeft;
  final double hitTop;
  final double hitRight;
  final double hitBottom;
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
    required this.tableGridInk,
    required this.tableGridOpacity,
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
    final defaultInk = _toHex(theme.colorScheme.onSurface);
    return OcrSvgPalette(
      background: _toHex(theme.colorScheme.surface),
      defaultInk: defaultInk,
      tableGridInk: defaultInk,
      tableGridOpacity: isDark ? 0.28 : 0.24,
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
  final String tableGridInk;
  final double tableGridOpacity;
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
  static const double _cropPadding = 22.0;

  /// Vertically proximate items in the same column whose left edges are within
  /// this threshold (of 1000) snap to a shared left edge without shifting
  /// items across columns or collapsing intentional indentation.
  static const double _leftSnapThreshold = 16.0;

  /// Minimum horizontal gap (in `0..1000` viewBox units) enforced between any
  /// two distinct items on the same row so glyphs never collide.
  static const double _minHorizontalGap = 14.0;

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
            size: decoded['z'] as String?,
            continuation: decoded['cont'] == 1,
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

    // 1. Compute page median line height and normalize every text item to a
    //    consistent base font size (honoring explicit `"z"` tiers or true
    //    multi-line callouts like `MG`).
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

    final baseFontSize = (medianH * 0.74).clamp(11.0, 26.0);

    final draftLayouts = <_DraftTextLayout>[];
    for (final item in textItems) {
      final text = item.text!.trim();
      final y1 = item.ymin * yScale;
      final y2 = item.ymax * yScale;
      final rawH = math.max(4.0, y2 - y1);
      final w = math.max(4.0, item.xmax - item.xmin);

      final isLarge =
          item.size == 'lg' || (rawH > medianH * 1.75 && text.length <= 6);
      final isSmall = item.size == 'sm' || rawH < medianH * 0.45;

      final targetFont = isLarge
          ? (baseFontSize * 1.32).clamp(12.0, 36.0)
          : isSmall
          ? (baseFontSize * 0.84).clamp(9.0, 22.0)
          : baseFontSize;

      final effectiveH = isLarge ? rawH : medianH;
      final widthEm = _estimateWidthEm(text);
      final baselineY = y2 - (effectiveH * 0.20);

      draftLayouts.add(
        _DraftTextLayout(
          item: item,
          text: text,
          y1: y1,
          y2: y2,
          boxWidth: w,
          heightBound: targetFont,
          fontSize: targetFont,
          baselineY: baselineY,
          constrainWidth: false,
          estimatedWidthEm: widthEm,
        ),
      );
    }

    // 2. Faithful, slope-aware row clustering directly from bounding boxes.
    //    Groups side-by-side items on the same visual line (including gently
    //    tilted 3-column rows like `Dextrose powder` | `Glucose / grape sugar`
    //    | `Used as nutritional supplement`) without merging stacked lines.
    final sortedByY = [...draftLayouts]
      ..sort((a, b) {
        final cmp = a.centerY.compareTo(b.centerY);
        return cmp != 0 ? cmp : a.x.compareTo(b.x);
      });

    final rows = <List<_DraftTextLayout>>[];
    final assigned = List<bool>.filled(sortedByY.length, false);

    for (var i = 0; i < sortedByY.length; i++) {
      if (assigned[i]) continue;
      assigned[i] = true;

      final row = <_DraftTextLayout>[sortedByY[i]];

      for (var j = i + 1; j < sortedByY.length; j++) {
        if (assigned[j]) continue;
        final cand = sortedByY[j];

        final lowestRowY = row.map((e) => e.centerY).reduce(math.max);
        if (cand.centerY - lowestRowY > medianH * 0.85) break;

        // Stacked items in the same column overlap horizontally -> separate rows.
        final overlapsHorizontally = row.any((existing) {
          final overlap =
              math.min(existing.item.xmax, cand.item.xmax) -
              math.max(existing.item.xmin, cand.item.xmin);
          return overlap > 4.0;
        });
        if (overlapsHorizontally) continue;

        var nearest = row.first;
        var minDx = double.infinity;
        for (final existing in row) {
          final dx = cand.x >= existing.item.xmax
              ? cand.x - existing.item.xmax
              : existing.x >= cand.item.xmax
              ? existing.x - cand.item.xmax
              : 0.0;
          if (dx < minDx) {
            minDx = dx;
            nearest = existing;
          }
        }
        if (!minDx.isFinite) minDx = 0.0;

        final maxLocalDelta = minDx >= 60.0
            ? medianH * 0.78
            : medianH * 0.45;
        final localDelta = (cand.centerY - nearest.centerY).abs();

        final minRowY = row.map((e) => e.centerY).reduce(math.min);
        final projectedSpanDelta =
            math.max(lowestRowY, cand.centerY) - math.min(minRowY, cand.centerY);

        if (localDelta > maxLocalDelta ||
            projectedSpanDelta > medianH * 1.55) {
          continue;
        }

        // Guard 1: do not pull `cand` into this row if another unassigned item
        // in `cand`'s column sits closer in Y to `nearest` than `cand` does.
        var blockedByCloserInSameCol = false;
        for (var k = i + 1; k < j; k++) {
          if (assigned[k]) continue;
          final mid = sortedByY[k];
          final hOverlap =
              math.min(mid.item.xmax, cand.item.xmax) -
              math.max(mid.item.xmin, cand.item.xmin);
          if (hOverlap > 4.0 &&
              (mid.centerY - nearest.centerY).abs() < localDelta) {
            blockedByCloserInSameCol = true;
            break;
          }
        }
        if (blockedByCloserInSameCol) continue;

        // Guard 2 (slope-aware peer check): if `cand` has a horizontal peer
        // in a different column that overlaps horizontally with `existing` in
        // `row`, only treat `cand` as belonging to `peer`'s row if `cand` is
        // not sloping upward against a downward-tilted row.
        var belongsToNextRowPeer = false;
        for (var k = i + 1; k < sortedByY.length; k++) {
          if (k == j || assigned[k]) continue;
          final peer = sortedByY[k];
          final peerHOverlapWithCand =
              math.min(peer.item.xmax, cand.item.xmax) -
              math.max(peer.item.xmin, cand.item.xmin);
          if (peerHOverlapWithCand > 4.0) continue;

          final peerDyToCand = (peer.centerY - cand.centerY).abs();
          if (peerDyToCand > medianH * 0.45) continue;

          for (final existing in row) {
            final overlap =
                math.min(existing.item.xmax, peer.item.xmax) -
                math.max(existing.item.xmin, peer.item.xmin);
            if (overlap > 4.0 &&
                (peer.centerY - existing.centerY).abs() >
                    peerDyToCand + medianH * 0.25) {
              if (cand.x > peer.x &&
                  cand.centerY < peer.centerY - medianH * 0.08) {
                continue;
              }
              belongsToNextRowPeer = true;
              break;
            }
          }
          if (belongsToNextRowPeer) break;
        }
        if (belongsToNextRowPeer) continue;

        assigned[j] = true;
        row.add(cand);
      }

      row.sort((a, b) => a.x.compareTo(b.x));
      final sharedBaseline =
          row.map((e) => e.baselineY).reduce((a, b) => a + b) / row.length;
      final sharedY1 = row.map((e) => e.y1).reduce(math.min);
      final sharedY2 = row.map((e) => e.y2).reduce(math.max);
      for (final item in row) {
        item.baselineY = sharedBaseline;
        item.y1 = sharedY1;
        item.y2 = sharedY2;
      }
      rows.add(row);
    }

    // 3. Initial horizontal fit on each row so adjacent cells never collide.
    for (final row in rows) {
      for (var i = 0; i < row.length; i++) {
        final curr = row[i];
        final naturalW = curr.estimatedWidthEm * curr.heightBound;
        final rightLimit = (i + 1 < row.length)
            ? math.max(
                curr.x + curr.boxWidth,
                row[i + 1].x - _minHorizontalGap,
              )
            : math.max(curr.x + curr.boxWidth, 990.0);
        final availableW = math.max(4.0, rightLimit - curr.x);

        if (naturalW <= availableW) {
          curr.fontSize = curr.heightBound;
          curr.boxWidth = naturalW;
          curr.constrainWidth = false;
        } else {
          final fittedFont = (availableW / curr.estimatedWidthEm).clamp(
            3.0,
            curr.heightBound,
          );
          curr.fontSize = fittedFont;
          final fittedW = curr.estimatedWidthEm * fittedFont;
          if (fittedW <= availableW + 0.5) {
            curr.boxWidth = fittedW;
            curr.constrainWidth = false;
          } else {
            curr.boxWidth = availableW;
            curr.constrainWidth = true;
          }
        }
      }
    }

    final laidOutMarks = [
      for (final item in items)
        if (item.isMark)
          _LaidOutMark(
            item: item,
            x1: item.xmin,
            x2: item.xmax,
            y1: item.ymin * yScale,
            y2: item.ymax * yScale,
          ),
    ];

    // 4. Gently smooth left-edge hand-jitter within `<= 16` units across
    //    vertically proximate items in the same column (keeps `500 mcg`,
    //    `.5 mg`, `1 mg`, `0.25 mg` cleanly aligned in Column 3 and left
    //    margins razor-sharp without ever moving an item across columns).
    _snapLocalColumnLeftEdges(
      rows: rows,
      laidOutMarks: laidOutMarks,
      medianH: medianH,
    );

    // 5. Tidy drawn `"k": "rule"` endpoints so horizontal rules in the same
    //    ruled block share crisp, aligned left & right edges.
    _tidyDrawnRules(laidOutMarks: laidOutMarks, medianH: medianH);

    // 6. Mandatory vertical & horizontal non-overlap pass across all rows and
    //    drawn rules so nothing ever overlaps or collides.
    _enforceVerticalNonOverlap(
      rows: rows,
      marks: laidOutMarks,
      minVerticalGap: medianH * 0.16,
    );

    for (final row in rows) {
      row.sort((a, b) => a.x.compareTo(b.x));
      for (var i = 0; i < row.length; i++) {
        final curr = row[i];
        if (i > 0) {
          final prev = row[i - 1];
          final prevRight = prev.x + prev.renderedWidth;
          final minGap = prev.item.kind == 'circle'
              ? 16.0
              : _minHorizontalGap;
          if (curr.x < prevRight + minGap) {
            curr.x = prevRight + minGap;
          }
        }

        final nextLimit = (i + 1 < row.length)
            ? math.max(curr.x + 12.0, row[i + 1].x - _minHorizontalGap)
            : 990.0;
        final maxW = math.max(4.0, nextLimit - curr.x);

        if (curr.renderedWidth > maxW) {
          final fittedFont = (maxW / curr.estimatedWidthEm).clamp(
            3.0,
            curr.fontSize,
          );
          curr.fontSize = fittedFont;
          final fittedW = curr.estimatedWidthEm * fittedFont;
          if (fittedW <= maxW + 0.5) {
            curr.boxWidth = fittedW;
            curr.constrainWidth = false;
          } else {
            curr.boxWidth = maxW;
            curr.constrainWidth = true;
          }
        } else if (!curr.constrainWidth) {
          curr.boxWidth = curr.renderedWidth;
        }
      }
    }

    // 7. Compute the tight ink bounding box after layout.
    var viewMinX = 0.0;
    var viewMinY = 0.0;
    var viewMaxX = 1000.0;
    var viewMaxY = fullHeight;

    if (cropToContent && (draftLayouts.isNotEmpty || laidOutMarks.isNotEmpty)) {
      var minX = double.infinity;
      var minY = double.infinity;
      var maxX = double.negativeInfinity;
      var maxY = double.negativeInfinity;

      for (final entry in draftLayouts) {
        final top = entry.baselineY - entry.fontSize * 0.92;
        final bottom = entry.baselineY + entry.fontSize * 0.35;
        final right = entry.x + entry.renderedWidth;
        if (entry.x < minX) minX = entry.x;
        if (top < minY) minY = top;
        if (right > maxX) maxX = right;
        if (bottom > maxY) maxY = bottom;
      }

      for (final mark in laidOutMarks) {
        if (mark.x1 < minX) minX = mark.x1;
        if (mark.y1 < minY) minY = mark.y1;
        if (mark.x2 > maxX) maxX = mark.x2;
        if (mark.y2 > maxY) maxY = mark.y2;
      }

      if (minX.isFinite && maxX > minX && minY.isFinite && maxY > minY) {
        final padY = _cropPadding * yScale;
        viewMinX = math.max(0.0, minX - _cropPadding);
        viewMaxX = math.min(1000.0, maxX + _cropPadding);
        viewMinY = math.max(0.0, minY - padY);
        viewMaxY = maxY + padY;
      }
    }

    final viewWidth = math.max(10.0, viewMaxX - viewMinX);
    final viewHeight = math.max(10.0, viewMaxY - viewMinY);
    final croppedAspect = (viewWidth / (viewHeight / yScale)) * safeAspect;

    final layoutByLine = {
      for (final entry in draftLayouts) entry.item.lineIndex: entry,
    };

    // 8. Compute non-overlapping full-slot selection hitboxes for every row &
    //    cell in reading order so touch/drag text selection has zero dead gaps.
    rows.sort((a, b) => a.first.baselineY.compareTo(b.first.baselineY));
    final rowTops = <double>[];
    final rowBottoms = <double>[];
    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      final glyphTop = row
          .map((c) => c.baselineY - c.fontSize * 0.88)
          .reduce(math.min);
      final glyphBottom = row
          .map((c) => c.baselineY + c.fontSize * 0.30)
          .reduce(math.max);

      final topBound = r == 0
          ? math.max(viewMinY, glyphTop - medianH * 0.35)
          : (rows[r - 1]
                        .map((c) => c.baselineY + c.fontSize * 0.30)
                        .reduce(math.max) +
                    glyphTop) /
                2;
      final bottomBound = r + 1 == rows.length
          ? math.min(viewMaxY, glyphBottom + medianH * 0.35)
          : (glyphBottom +
                    rows[r + 1]
                        .map((c) => c.baselineY - c.fontSize * 0.88)
                        .reduce(math.min)) /
                2;

      rowTops.add(math.min(glyphTop, topBound));
      rowBottoms.add(math.max(glyphBottom, bottomBound));
    }

    final textLayouts = <OcrSvgLaidOutText>[];
    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      row.sort((a, b) => a.x.compareTo(b.x));
      final hitTop = rowTops[r];
      final hitBottom = rowBottoms[r];

      for (var i = 0; i < row.length; i++) {
        final entry = row[i];
        final renderedW = entry.renderedWidth;
        final hitLeft = i == 0
            ? math.max(viewMinX, entry.x - 10.0)
            : (row[i - 1].x + row[i - 1].renderedWidth + entry.x) / 2;
        final hitRight = i + 1 == row.length
            ? math.min(viewMaxX, entry.x + renderedW + 10.0)
            : (entry.x + renderedW + row[i + 1].x) / 2;

        textLayouts.add(
          OcrSvgLaidOutText(
            item: entry.item,
            x: entry.x,
            fontSize: entry.fontSize,
            baselineY: entry.baselineY,
            boxWidth: renderedW,
            hitLeft: math.min(entry.x, hitLeft),
            hitTop: hitTop,
            hitRight: math.max(entry.x + renderedW, hitRight),
            hitBottom: hitBottom,
          ),
        );
      }
    }

    // 9. Emit SVG: background -> highlights -> marks -> text.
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

    for (final mark in laidOutMarks) {
      final item = mark.item;
      final ink = item.kind == 'rule' && item.color == null
          ? palette.tableGridInk
          : palette.resolveInk(item.color);
      final opacityAttr = item.kind == 'rule' && item.color == null
          ? ' stroke-opacity="${palette.tableGridOpacity}"'
          : '';
      final x1 = mark.x1;
      final x2 = mark.x2;
      final y1 = mark.y1;
      final y2 = mark.y2;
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
          final laidText = layoutByLine[item.lineIndex];
          final cx = laidText != null
              ? laidText.x + laidText.renderedWidth / 2
              : (x1 + x2) / 2;
          final cy = laidText != null
              ? laidText.baselineY - laidText.fontSize * 0.34
              : (y1 + y2) / 2;
          final r = laidText != null
              ? math.max(
                  (laidText.fontSize * 0.64).clamp(6.0, 12.0),
                  laidText.renderedWidth * 0.56 + 2.0,
                )
              : (math.min(w, h) / 2).clamp(6.0, 13.0);
          out.writeln(
            '<circle cx="${_f(cx)}" cy="${_f(cy)}" r="${_f(r)}" '
            'fill="none" stroke="$ink" stroke-width="1.6"/>',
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
          final strokeW = (isHorizontal ? h : w).clamp(1.1, 2.0);

          if (isHorizontal) {
            final midY = (y1 + y2) / 2;
            out.writeln(
              '<line x1="${_f(x1)}" y1="${_f(midY)}" x2="${_f(x2)}" y2="${_f(midY)}" '
              'stroke="$ink"$opacityAttr stroke-width="${_f(strokeW)}" stroke-linecap="round"/>',
            );
          } else {
            final midX = (x1 + x2) / 2;
            out.writeln(
              '<line x1="${_f(midX)}" y1="${_f(y1)}" x2="${_f(midX)}" y2="${_f(y2)}" '
              'stroke="$ink"$opacityAttr stroke-width="${_f(strokeW)}" stroke-linecap="round"/>',
            );
          }
      }
    }

    final orderedLayouts = [
      for (final row in rows) ...row,
    ];
    for (final entry in orderedLayouts) {
      final item = entry.item;
      final ink = item.hasIllegible
          ? palette.illegibleBadge
          : palette.resolveInk(item.color);

      final renderedW = entry.renderedWidth;
      final isCircledDigit = item.kind == 'circle' && entry.text.length <= 2;
      final textX = isCircledDigit ? entry.x + renderedW / 2 : entry.x;
      final anchorAttr = isCircledDigit ? ' text-anchor="middle"' : '';
      final textLengthAttr = (!isCircledDigit && entry.constrainWidth)
          ? ' textLength="${_f(renderedW)}" lengthAdjust="spacingAndGlyphs"'
          : '';

      out.writeln(
        '<text x="${_f(textX)}" y="${_f(entry.baselineY)}" '
        'fill="$ink" font-size="${_f(entry.fontSize)}" '
        'font-family="sans-serif"$anchorAttr$textLengthAttr'
        '${item.hasIllegible ? ' font-style="italic"' : ''}>'
        '${_escapeXml(entry.text)}</text>',
      );

      if (item.strikethrough) {
        final midY = (entry.y1 + entry.y2) / 2;
        out.writeln(
          '<line x1="${_f(entry.x)}" y1="${_f(midY)}" '
          'x2="${_f(entry.x + renderedW)}" y2="${_f(midY)}" '
          'stroke="$ink" stroke-width="2.2" stroke-linecap="round"/>',
        );
      }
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

  /// Snaps left edges among vertically proximate items in the same column
  /// (`|dx| <= 16.0`) without moving items across columns or collapsing
  /// intentional indentation.
  static void _snapLocalColumnLeftEdges({
    required List<List<_DraftTextLayout>> rows,
    required List<_LaidOutMark> laidOutMarks,
    required double medianH,
  }) {
    if (rows.length < 2) return;

    final horizontalRules = [
      for (final m in laidOutMarks)
        if (m.item.kind == 'rule' && (m.x2 - m.x1) > (m.y2 - m.y1)) m,
    ];

    bool hasRuleBetween(double yTop, double yBottom, double x) =>
        horizontalRules.any((r) {
          final ry = (r.y1 + r.y2) / 2;
          return ry > yTop && ry < yBottom && x >= r.x1 - 10 && x <= r.x2 + 10;
        });

    final allCells = [
      for (final row in rows)
        for (final cell in row)
          if (!(row.length == 1 && cell.item.highlighted)) cell,
    ]..sort((a, b) => a.centerY.compareTo(b.centerY));

    final visited = <int>{};
    for (var i = 0; i < allCells.length; i++) {
      final anchor = allCells[i];
      if (visited.contains(anchor.item.lineIndex)) continue;

      final cluster = <_DraftTextLayout>[anchor];
      var prevY = anchor.centerY;

      for (var j = i + 1; j < allCells.length; j++) {
        final cand = allCells[j];
        if (visited.contains(cand.item.lineIndex)) continue;
        if (cand.centerY - prevY > medianH * 2.8) break;
        if ((cand.centerY - prevY).abs() < medianH * 0.25) continue;
        if (hasRuleBetween(prevY, cand.centerY, anchor.x)) break;

        if ((cand.x - anchor.x).abs() <= _leftSnapThreshold) {
          cluster.add(cand);
          prevY = cand.centerY;
        }
      }

      if (cluster.length >= 2) {
        final sortedXs = [for (final c in cluster) c.x]..sort();
        final sharedX = sortedXs[sortedXs.length ~/ 2];
        for (final c in cluster) {
          c.x = sharedX;
          visited.add(c.item.lineIndex);
        }
      }
    }
  }

  /// Aligns left/right endpoints of stacked drawn horizontal `"k": "rule"` lines
  /// that belong to the same table so hand-drawn rule ends line up cleanly.
  static void _tidyDrawnRules({
    required List<_LaidOutMark> laidOutMarks,
    required double medianH,
  }) {
    final hRules = [
      for (final m in laidOutMarks)
        if (m.item.kind == 'rule' && (m.x2 - m.x1) > (m.y2 - m.y1)) m,
    ]..sort((a, b) => a.y1.compareTo(b.y1));

    if (hRules.length < 2) return;

    final visited = <int>{};
    for (var i = 0; i < hRules.length; i++) {
      if (visited.contains(i)) continue;
      final group = <int>[i];
      var prevY = (hRules[i].y1 + hRules[i].y2) / 2;

      for (var j = i + 1; j < hRules.length; j++) {
        if (visited.contains(j)) continue;
        final currY = (hRules[j].y1 + hRules[j].y2) / 2;
        if (currY - prevY > medianH * 4.5) break;

        final overlap =
            math.min(hRules[i].x2, hRules[j].x2) -
            math.max(hRules[i].x1, hRules[j].x1);
        final minSpan = math.min(
          hRules[i].x2 - hRules[i].x1,
          hRules[j].x2 - hRules[j].x1,
        );
        if (overlap >= minSpan * 0.75 &&
            (hRules[j].x1 - hRules[i].x1).abs() <= 35.0 &&
            (hRules[j].x2 - hRules[i].x2).abs() <= 35.0) {
          group.add(j);
          prevY = currY;
        }
      }

      if (group.length >= 2) {
        final lefts = [for (final idx in group) hRules[idx].x1]..sort();
        final rights = [for (final idx in group) hRules[idx].x2]..sort();
        final sharedLeft = lefts[lefts.length ~/ 2];
        final sharedRight = rights[rights.length ~/ 2];
        for (final idx in group) {
          hRules[idx].x1 = sharedLeft;
          hRules[idx].x2 = sharedRight;
          visited.add(idx);
        }
      }
    }
  }

  /// Ensures consecutive rows never overlap vertically and keeps drawn
  /// horizontal rules centered cleanly between rows rather than slicing text.
  static void _enforceVerticalNonOverlap({
    required List<List<_DraftTextLayout>> rows,
    required List<_LaidOutMark> marks,
    required double minVerticalGap,
  }) {
    if (rows.length < 2) return;
    rows.sort((a, b) => a.first.baselineY.compareTo(b.first.baselineY));

    for (var r = 1; r < rows.length; r++) {
      final prevRow = rows[r - 1];
      final currRow = rows[r];

      final prevBottom = prevRow
          .map((c) => c.baselineY + c.fontSize * 0.26)
          .reduce(math.max);
      final currTop = currRow
          .map((c) => c.baselineY - c.fontSize * 0.82)
          .reduce(math.min);

      if (currTop < prevBottom + minVerticalGap) {
        final shiftY = (prevBottom + minVerticalGap) - currTop;
        final prevMidY =
            prevRow
                .map((c) => c.baselineY - c.fontSize * 0.30)
                .reduce((a, b) => a + b) /
            prevRow.length;

        for (var k = r; k < rows.length; k++) {
          for (final cell in rows[k]) {
            cell.shiftY(shiftY);
          }
        }
        for (final mark in marks) {
          final isHorizontal = (mark.x2 - mark.x1) >= (mark.y2 - mark.y1);
          if (isHorizontal) {
            final midY = (mark.y1 + mark.y2) / 2;
            if (midY > prevMidY) {
              mark.y1 += shiftY;
              mark.y2 += shiftY;
            }
          } else {
            if (mark.y1 >= currTop - 2.0) {
              mark.y1 += shiftY;
              mark.y2 += shiftY;
            } else if (mark.y2 > currTop + 2.0) {
              mark.y2 += shiftY;
            }
          }
        }
      }
    }

    // Center any horizontal rule between `rows[r - 1]` and `rows[r]` if it
    // sits closer than 2.5 units to either row's glyphs.
    for (var r = 1; r < rows.length; r++) {
      final prevBottom = rows[r - 1]
          .map((c) => c.baselineY + c.fontSize * 0.24)
          .reduce(math.max);
      final currTop = rows[r]
          .map((c) => c.baselineY - c.fontSize * 0.80)
          .reduce(math.min);
      if (currTop <= prevBottom) continue;

      for (final mark in marks) {
        if (mark.item.kind != 'rule') continue;
        final isHorizontal = (mark.x2 - mark.x1) >= (mark.y2 - mark.y1);
        if (!isHorizontal) continue;
        final midY = (mark.y1 + mark.y2) / 2;
        if (midY >= prevBottom - 3.0 && midY <= currTop + 3.0) {
          if (midY < prevBottom + 2.5 || midY > currTop - 2.5) {
            final halfH = (mark.y2 - mark.y1) / 2;
            final targetY = (prevBottom + currTop) / 2;
            mark.y1 = targetY - halfH;
            mark.y2 = targetY + halfH;
          }
        }
      }
    }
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

class _LaidOutMark {
  _LaidOutMark({
    required this.item,
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
  });

  final OcrSvgItem item;
  double x1;
  double y1;
  double x2;
  double y2;
}

class _DraftTextLayout {
  _DraftTextLayout({
    required this.item,
    required this.text,
    required this.y1,
    required this.y2,
    required this.boxWidth,
    required this.heightBound,
    required this.fontSize,
    required this.baselineY,
    required this.constrainWidth,
    required this.estimatedWidthEm,
  }) : x = item.xmin;

  final OcrSvgItem item;
  final String text;
  final double heightBound;
  final double estimatedWidthEm;

  double y1;
  double y2;
  double fontSize;
  bool constrainWidth;
  double x;
  double boxWidth;
  double baselineY;

  double get centerY => (y1 + y2) / 2;

  double get renderedWidth =>
      constrainWidth ? boxWidth : estimatedWidthEm * fontSize;

  void shiftY(double delta) {
    y1 += delta;
    y2 += delta;
    baselineY += delta;
  }
}
