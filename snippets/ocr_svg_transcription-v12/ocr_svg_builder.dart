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
    this.constrainWidth = false,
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

  /// Whether SVG constrained this text horizontally via `textLength`.
  final bool constrainWidth;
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
      tableGridOpacity: isDark ? 0.26 : 0.22,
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

  static final RegExp _hasDigit = RegExp(r'\d');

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
    //    Groups side-by-side items on the same visual line—including tilted
    //    3-column rows (`Dextrose powder` | `Glucose / grape sugar` | `Used as
    //    nutritional supplement`) and wide left-to-right sloped table pairs
    //    (`Alprazolam` -> `0.25 mg`)—without merging stacked column entries.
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
        if (cand.centerY - lowestRowY > medianH * 1.38) break;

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

        final candW = cand.item.xmax - cand.item.xmin;
        final nearestW = nearest.item.xmax - nearest.item.xmin;
        final isLeftToRightWideHop =
            cand.x > nearest.item.xmax &&
            minDx >= 200.0 &&
            candW <= 420.0 &&
            nearestW <= 420.0;

        final maxLocalDelta = isLeftToRightWideHop
            ? medianH * 1.35
            : minDx >= 60.0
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

        // Guard 2: if `cand` has an unassigned horizontal peer in another
        // column that is significantly closer to `cand` in Y than `cand` is
        // to `nearest`, leave `cand` with its own horizontal peer.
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

          if (peerDyToCand + medianH * 0.25 < localDelta) {
            final isGentleDownwardTilt =
                cand.x > peer.x &&
                cand.centerY < peer.centerY - medianH * 0.08 &&
                localDelta <= medianH * 0.78;
            if (!isGentleDownwardTilt) {
              belongsToNextRowPeer = true;
              break;
            }
          }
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
    //    vertically proximate items in the same column without ever moving an
    //    item across columns or altering font sizes.
    _snapLocalColumnLeftEdges(
      rows: rows,
      laidOutMarks: laidOutMarks,
      medianH: medianH,
    );

    // 5. Tidy drawn `"k": "rule"` endpoints so horizontal rules in the same
    //    ruled block share aligned left & right edges.
    _tidyDrawnRules(laidOutMarks: laidOutMarks, medianH: medianH);

    // 6. Draw faithful table grid lines in open whitespace channels between
    //    columns and between rows WITHOUT altering any cell's x or fontSize.
    final syntheticRules = _drawFaithfulTableLines(
      rows: rows,
      laidOutMarks: laidOutMarks,
      yScale: yScale,
      medianH: medianH,
    );

    // 7. Mandatory vertical & horizontal non-overlap pass across all rows and
    //    rules so nothing ever overlaps or collides.
    final allMarks = [...laidOutMarks, ...syntheticRules];
    _enforceVerticalNonOverlap(
      rows: rows,
      marks: allMarks,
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

    // 8. Compute the tight ink bounding box after layout.
    var viewMinX = 0.0;
    var viewMinY = 0.0;
    var viewMaxX = 1000.0;
    var viewMaxY = fullHeight;

    if (cropToContent && (draftLayouts.isNotEmpty || allMarks.isNotEmpty)) {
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

      for (final mark in allMarks) {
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

    // 9. Compute non-overlapping full-slot selection hitboxes for every row &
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
            constrainWidth: entry.constrainWidth,
          ),
        );
      }
    }

    // 10. Emit SVG: background -> highlights -> marks -> text.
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

    for (final mark in allMarks) {
      final item = mark.item;
      final isTableRule =
          mark.isSyntheticTableRule ||
          (item.kind == 'rule' && item.color == null);
      final ink = isTableRule
          ? palette.tableGridInk
          : palette.resolveInk(item.color);
      final opacityAttr = isTableRule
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
          final strokeW = mark.isSyntheticTableRule
              ? 1.0
              : (isHorizontal ? h : w).clamp(1.0, 1.8);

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

  /// Draws clean horizontal row dividers and vertical column dividers for
  /// multi-column tables while keeping every text cell's `x` and `fontSize`
  /// 100% faithful to its bounding box.
  static List<_LaidOutMark> _drawFaithfulTableLines({
    required List<List<_DraftTextLayout>> rows,
    required List<_LaidOutMark> laidOutMarks,
    required double yScale,
    required double medianH,
  }) {
    final synthetic = <_LaidOutMark>[];
    if (rows.length < 2) return synthetic;

    bool isMultiColumnRow(List<_DraftTextLayout> row) {
      if (row.length < 2) return false;
      if (row.any((c) => c.item.highlighted)) return false;

      var separatedPairs = 0;
      for (var i = 1; i < row.length; i++) {
        final gap = row[i].x - (row[i - 1].x + row[i - 1].renderedWidth);
        if (gap >= 24.0) {
          separatedPairs++;
        }
      }
      if (separatedPairs >= 2) return true;
      if (separatedPairs == 1) {
        final gap = row[1].x - (row[0].x + row[0].renderedWidth);
        if (gap >= 36.0) return true;
        return gap >= _minHorizontalGap && row[0].renderedWidth >= 180.0;
      }
      return false;
    }

    var r = 0;
    while (r < rows.length) {
      if (!isMultiColumnRow(rows[r])) {
        r++;
        continue;
      }

      var blockMinX = rows[r].map((c) => c.x).reduce(math.min);
      var blockMaxX = rows[r]
          .map((c) => c.x + c.renderedWidth)
          .reduce(math.max);

      var blockStart = r;
      var blockEnd = r + 1;
      while (blockEnd < rows.length) {
        final nextRow = rows[blockEnd];
        if (nextRow.any((c) => c.item.highlighted)) break;

        final prevBottom = rows[blockEnd - 1].map((e) => e.y2).reduce(math.max);
        final nextTop = nextRow.map((e) => e.y1).reduce(math.min);
        if (nextTop - prevBottom > medianH * 2.2) break;

        final rowMinX = nextRow.map((c) => c.x).reduce(math.min);
        final rowMaxX = nextRow
            .map((c) => c.x + c.renderedWidth)
            .reduce(math.max);
        final rowSpan = rowMaxX - rowMinX;
        final hasWideProseCell = nextRow.any((c) => c.renderedWidth > 430.0);
        if (hasWideProseCell ||
            (nextRow.length == 1 && rowSpan > (blockMaxX - blockMinX) * 0.72)) {
          break;
        }

        if (rowMaxX < blockMinX - 25.0 || rowMinX > blockMaxX + 25.0) {
          break;
        }

        if (isMultiColumnRow(nextRow)) {
          blockMinX = math.min(blockMinX, rowMinX);
          blockMaxX = math.max(blockMaxX, rowMaxX);
        }
        blockEnd++;
      }

      final tableRows = rows.sublist(blockStart, blockEnd);
      if (tableRows.where(isMultiColumnRow).length < 2) {
        r = blockEnd;
        continue;
      }

      // 1. Find open vertical whitespace channels across ALL cells in the table
      //    block without ever moving any text cell. Merging overlapping cell
      //    ink intervals guarantees no vertical line ever crosses a glyph.
      final allIntervals = [
        for (final row in tableRows)
          for (final cell in row)
            (left: cell.x, right: cell.x + cell.renderedWidth),
      ]..sort((a, b) => a.left.compareTo(b.left));

      final mergedEnvelopes = <({double left, double right})>[];
      for (final interval in allIntervals) {
        if (mergedEnvelopes.isEmpty) {
          mergedEnvelopes.add(interval);
        } else {
          final last = mergedEnvelopes.last;
          if (interval.left <= last.right + 16.0) {
            mergedEnvelopes[mergedEnvelopes.length - 1] = (
              left: last.left,
              right: math.max(last.right, interval.right),
            );
          } else {
            mergedEnvelopes.add(interval);
          }
        }
      }

      final tableMinX = math.max(0.0, mergedEnvelopes.first.left - 8.0);
      final tableMaxX = math.min(1000.0, mergedEnvelopes.last.right + 10.0);
      final leftEdgeThreshold = mergedEnvelopes.first.right + 12.0;

      // 2. Identify record-starting rows and add subtle vertical breathing room
      //    so horizontal rules sit cleanly in open air between rows.
      final firstRowHasDigits = tableRows.first.any(
        (c) => _hasDigit.hasMatch(c.text),
      );
      final hasHeaderRow =
          isMultiColumnRow(tableRows.first) &&
          !firstRowHasDigits &&
          tableRows.first.first.x <= leftEdgeThreshold;

      bool rowIntervalsOverlap(
        List<_DraftTextLayout> a,
        List<_DraftTextLayout> b,
      ) {
        for (final ca in a) {
          final aLeft = ca.x;
          final aRight = ca.x + ca.renderedWidth;
          for (final cb in b) {
            final bLeft = cb.x;
            final bRight = cb.x + cb.renderedWidth;
            if (math.min(aRight, bRight) - math.max(aLeft, bLeft) > 8.0) {
              return true;
            }
          }
        }
        return false;
      }

      final recordStartIndices = <int>[
        if (hasHeaderRow && tableRows.length > 1) 1,
      ];
      final scanStart = hasHeaderRow ? 2 : 1;
      for (var i = scanStart; i < tableRows.length; i++) {
        final currRow = tableRows[i];
        final prevRow = tableRows[i - 1];
        if (currRow.any((c) => c.item.continuation)) continue;

        final startsInLeftCol = currRow.first.x <= leftEdgeThreshold;
        if (startsInLeftCol) {
          final firstWord = currRow.first.text;
          final startsLowercase =
              firstWord.isNotEmpty &&
              firstWord[0].toLowerCase() == firstWord[0] &&
              firstWord[0].toUpperCase() != firstWord[0];
          if (!startsLowercase) {
            recordStartIndices.add(i);
          }
        } else if (rowIntervalsOverlap(currRow, prevRow)) {
          recordStartIndices.add(i);
        }
      }

      final tableOrigTopY = tableRows.first.map((c) => c.y1).reduce(math.min);
      final tableOrigBottomY = tableRows.last.map((c) => c.y2).reduce(math.max);
      final origRowBounds = [
        for (final row in tableRows)
          (
            y1: row.map((c) => c.y1).reduce(math.min),
            y2: row.map((c) => c.y2).reduce(math.max),
          ),
      ];

      final rowShifts = List<double>.filled(tableRows.length, 0.0);
      var cumShiftY = 0.0;
      for (var i = 0; i < tableRows.length; i++) {
        if (hasHeaderRow && i == 1) {
          cumShiftY += medianH * 0.24;
        } else if (i >= 1 && recordStartIndices.contains(i)) {
          cumShiftY += medianH * 0.16;
        }
        rowShifts[i] = cumShiftY;
        if (cumShiftY > 0) {
          for (final cell in tableRows[i]) {
            cell.shiftY(cumShiftY);
          }
        }
      }

      final postTableShiftY = cumShiftY + medianH * 0.20;
      for (var after = blockEnd; after < rows.length; after++) {
        for (final cell in rows[after]) {
          cell.shiftY(postTableShiftY);
        }
      }

      for (final mark in laidOutMarks) {
        final markMidY = (mark.y1 + mark.y2) / 2;
        if (mark.y1 >= tableOrigBottomY - 2.0) {
          mark.y1 += postTableShiftY;
          mark.y2 += postTableShiftY;
        } else if (mark.y2 > tableOrigTopY - 2.0) {
          var bestRow = 0;
          var bestDist = double.infinity;
          for (var i = 0; i < origRowBounds.length; i++) {
            final b = origRowBounds[i];
            final dist = markMidY < b.y1
                ? b.y1 - markMidY
                : markMidY > b.y2
                ? markMidY - b.y2
                : 0.0;
            if (dist < bestDist) {
              bestDist = dist;
              bestRow = i;
            }
          }
          final delta = rowShifts[bestRow];
          mark.y1 += delta;
          mark.y2 += delta;
        }
      }

      final tableTopY = tableRows.first.map((c) => c.y1).reduce(math.min) - 4.0;
      final tableBottomY =
          tableRows.last.map((c) => c.y2).reduce(math.max) + medianH * 0.18;

      // Align existing drawn horizontal rules inside this table to [tableMinX, tableMaxX]
      // so drawn rules and grid lines share exact endpoints.
      for (final mark in laidOutMarks) {
        if (mark.item.kind != 'rule') continue;
        final isHorizontal = (mark.x2 - mark.x1) > (mark.y2 - mark.y1);
        if (!isHorizontal) continue;
        final midY = (mark.y1 + mark.y2) / 2;
        if (midY >= tableTopY - medianH * 0.5 &&
            midY <= tableBottomY + medianH * 0.5) {
          mark.x1 = tableMinX;
          mark.x2 = tableMaxX;
        }
      }

      bool hasHorizontalRuleNear(double y) => laidOutMarks.any(
        (m) =>
            m.item.kind == 'rule' &&
            (m.x2 - m.x1) > (m.y2 - m.y1) &&
            ((m.y1 + m.y2) / 2 - y).abs() <= medianH * 0.30,
      );

      for (final recIdx in recordStartIndices) {
        final prevBottom = tableRows[recIdx - 1]
            .map((c) => c.y2)
            .reduce(math.max);
        final currTop = tableRows[recIdx].map((c) => c.y1).reduce(math.min);
        final ruleY = (prevBottom + currTop) / 2;
        if (!hasHorizontalRuleNear(ruleY)) {
          synthetic.add(
            _syntheticRule(
              x1: tableMinX,
              y1: ruleY - 0.5,
              x2: tableMaxX,
              y2: ruleY + 0.5,
              yScale: yScale,
            ),
          );
        }
      }

      if (!hasHorizontalRuleNear(tableBottomY)) {
        synthetic.add(
          _syntheticRule(
            x1: tableMinX,
            y1: tableBottomY - 0.5,
            x2: tableMaxX,
            y2: tableBottomY + 0.5,
            yScale: yScale,
          ),
        );
      }

      // 3. Draw vertical column dividers in open whitespace channels.
      final existingVerticalRules = [
        for (final m in laidOutMarks)
          if (m.item.kind == 'rule' &&
              (m.y2 - m.y1) > (m.x2 - m.x1) &&
              m.y2 >= tableTopY - medianH &&
              m.y1 <= tableBottomY + medianH)
            m,
      ];

      for (var envIdx = 0; envIdx < mergedEnvelopes.length - 1; envIdx++) {
        final channelLeft = mergedEnvelopes[envIdx].right;
        final channelRight = mergedEnvelopes[envIdx + 1].left;
        if (channelRight - channelLeft < 14.0) continue;

        final dividerX = (channelLeft + channelRight) / 2;
        final nearbyDrawn = existingVerticalRules.where(
          (m) => ((m.x1 + m.x2) / 2 - dividerX).abs() <= 28.0,
        );
        if (nearbyDrawn.isNotEmpty) {
          for (final m in nearbyDrawn) {
            m.y1 = math.min(m.y1, tableTopY);
            m.y2 = math.max(m.y2, tableBottomY);
          }
        } else {
          synthetic.add(
            _syntheticRule(
              x1: dividerX - 0.5,
              y1: tableTopY,
              x2: dividerX + 0.5,
              y2: tableBottomY,
              yScale: yScale,
            ),
          );
        }
      }

      r = blockEnd;
    }

    return synthetic;
  }

  static _LaidOutMark _syntheticRule({
    required double x1,
    required double y1,
    required double x2,
    required double y2,
    required double yScale,
  }) {
    return _LaidOutMark(
      item: OcrSvgItem(
        lineIndex: -1,
        ymin: y1 / yScale,
        xmin: x1,
        ymax: y2 / yScale,
        xmax: x2,
        kind: 'rule',
      ),
      x1: x1,
      y1: y1,
      x2: x2,
      y2: y2,
      isSyntheticTableRule: true,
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

  /// Ensures consecutive rows never overlap vertically and keeps horizontal
  /// rules centered cleanly between rows rather than slicing text.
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
    this.isSyntheticTableRule = false,
  });

  final OcrSvgItem item;
  final bool isSyntheticTableRule;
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
