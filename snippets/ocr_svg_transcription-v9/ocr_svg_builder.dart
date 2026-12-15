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

  /// Baseline Y in viewBox units (including any table vertical spacing).
  final double baselineY;

  /// Rendered text width in viewBox units.
  final double boxWidth;

  /// Expanded non-overlapping touch/selection hitbox bounds in viewBox units.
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
      tableGridOpacity: isDark ? 0.24 : 0.20,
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

  /// Vertically nearby lines whose left edges are within this threshold (of 1000)
  /// snap to a shared left margin without collapsing intentional indentation.
  static const double _leftSnapThreshold = 15.0;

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

    // 2. Column-stepped, slope-aware row clustering.
    //    Compares each candidate against the horizontally nearest cell already
    //    in the row (`0.72 * medianH` per column hop, `1.45 * medianH` total
    //    span across wide 3-column rows) so slanted 3-column rows (e.g.
    //    `Dextrose powder` | `Glucose / grape sugar` | `Used as nutritional supplement`)
    //    stay on one row without pulling stacked cells from adjacent rows.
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
        if (cand.centerY - lowestRowY > medianH * 0.80) break;

        // Stacked lines in the same column overlap horizontally -> separate rows.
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

        final maxLocalDelta = minDx >= 70.0
            ? medianH * 0.72
            : medianH * 0.44;
        final localDelta = (cand.centerY - nearest.centerY).abs();

        final minRowY = row.map((e) => e.centerY).reduce(math.min);
        final projectedSpanDelta =
            math.max(lowestRowY, cand.centerY) - math.min(minRowY, cand.centerY);

        if (localDelta > maxLocalDelta ||
            projectedSpanDelta > medianH * 1.45) {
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
        // NOT above `peer` on a downward-sloping row (i.e. when `cand.x > peer.x`,
        // `cand.centerY` must be >= `peer.centerY - 0.12 * medianH`).
        var belongsToNextRowPeer = false;
        for (var k = i + 1; k < sortedByY.length; k++) {
          if (k == j || assigned[k]) continue;
          final peer = sortedByY[k];
          final peerHOverlapWithCand =
              math.min(peer.item.xmax, cand.item.xmax) -
              math.max(peer.item.xmin, cand.item.xmin);
          if (peerHOverlapWithCand > 4.0) continue;

          final peerDyToCand = (peer.centerY - cand.centerY).abs();
          if (peerDyToCand > medianH * 0.42) continue;

          for (final existing in row) {
            final overlap =
                math.min(existing.item.xmax, peer.item.xmax) -
                math.max(existing.item.xmin, peer.item.xmin);
            if (overlap > 4.0 &&
                (peer.centerY - existing.centerY).abs() >
                    peerDyToCand + medianH * 0.25) {
              // On a left-to-right downward page tilt, a right-hand cell on
              // Row N sits higher than Row N+1's left-hand peer (`cand.centerY < peer.centerY`).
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

    // Initial horizontal fit on each row before table/margin snapping.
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

    // 3. Snap left edges of vertically proximate lines at the same margin
    //    without chaining across the entire page or collapsing indentation.
    _snapLocalLeftMargins(
      rows: rows,
      laidOutMarks: laidOutMarks,
      medianH: medianH,
    );

    // 4. Layout true multi-column tables: include leading sparse rows (like
    //    `Phenobarbital | Phenobarbital Tablet | 15` -> `30` -> `40 MG` -> `70`),
    //    filter out 1-cell outlier columns (like `"`), route single-cell rows
    //    to their true column via left-edge midpoints, clamp cell widths to
    //    column boundaries, and synthesize crisp horizontal & vertical rules.
    final syntheticRules = _layoutTables(
      rows: rows,
      laidOutMarks: laidOutMarks,
      yScale: yScale,
      medianH: medianH,
    );

    // 5. Mandatory vertical & horizontal non-overlap pass across all rows and
    //    rules so nothing ever overlaps or collides.
    final allMarks = [...laidOutMarks, ...syntheticRules];
    _enforceVerticalNonOverlap(
      rows: rows,
      marks: allMarks,
      minVerticalGap: medianH * 0.14,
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

    // 6. Compute the tight ink bounding box after layout & table expansion.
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

    // 7. Compute non-overlapping full-slot selection hitboxes for every row &
    //    cell so mobile long-press / drag text selection has zero dead zones.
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

    // 8. Emit SVG: background -> highlights -> marks -> text.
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
      final ink = mark.isSyntheticTableRule
          ? palette.tableGridInk
          : palette.resolveInk(item.color);
      final opacityAttr = mark.isSyntheticTableRule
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
              : (isHorizontal ? h : w).clamp(1.2, 2.4);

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

  /// Ensures consecutive rows never overlap vertically, shifting subsequent
  /// rows and any horizontal rules below `rows[r - 1]` down.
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
  }

  /// Snaps left edges among vertically proximate lines without chaining across
  /// the whole page or collapsing intentional indentation.
  static void _snapLocalLeftMargins({
    required List<List<_DraftTextLayout>> rows,
    required List<_LaidOutMark> laidOutMarks,
    required double medianH,
  }) {
    if (rows.length < 2) return;

    final horizontalRules = [
      for (final m in laidOutMarks)
        if (m.item.kind == 'rule' && (m.x2 - m.x1) > (m.y2 - m.y1)) m,
    ];

    bool hasRuleBetween(double yTop, double yBottom) => horizontalRules.any((r) {
      final ry = (r.y1 + r.y2) / 2;
      return ry > yTop && ry < yBottom;
    });

    final visited = <int>{};
    for (var r = 0; r < rows.length; r++) {
      if (rows[r].length == 1 && rows[r].first.item.highlighted) continue;

      final anchor = rows[r].first;
      if (visited.contains(anchor.item.lineIndex)) continue;

      final cluster = <_DraftTextLayout>[anchor];
      var prevY = anchor.centerY;

      for (var next = r + 1; next < rows.length; next++) {
        if (rows[next].length == 1 && rows[next].first.item.highlighted) {
          continue;
        }
        final cand = rows[next].first;
        if (cand.centerY - prevY > medianH * 2.4) break;
        if (hasRuleBetween(prevY, cand.centerY)) break;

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

  /// Aligns both headered and headerless multi-column tables (including tables
  /// with sparse leading/middle/trailing rows like `Phenobarbital | Phenobarbital Tablet | 15`
  /// followed by `30`, `40 MG`, `70`), eliminates bogus 1-cell columns from
  /// inline ditto marks (`"`), locks single-cell rows to their true column via
  /// left-edge midpoints, clamps cell widths to column bounds, and draws
  /// consistent horizontal and vertical table rules.
  static List<_LaidOutMark> _layoutTables({
    required List<List<_DraftTextLayout>> rows,
    required List<_LaidOutMark> laidOutMarks,
    required double yScale,
    required double medianH,
  }) {
    final synthetic = <_LaidOutMark>[];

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

      var seedMinX = rows[r].map((c) => c.x).reduce(math.min);
      var seedMaxX = rows[r]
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

        // A wide prose/paragraph line spanning across columns ends the table.
        final rowMinX = nextRow.map((c) => c.x).reduce(math.min);
        final rowMaxX = nextRow
            .map((c) => c.x + c.renderedWidth)
            .reduce(math.max);
        final rowSpan = rowMaxX - rowMinX;
        final hasWideProseCell = nextRow.any((c) => c.renderedWidth > 430.0);
        if (hasWideProseCell ||
            (nextRow.length == 1 && rowSpan > (seedMaxX - seedMinX) * 0.72)) {
          break;
        }

        // Any non-prose row whose cells sit inside the table's horizontal span
        // (including sparse right-column rows like `[30]` or `[40, MG]`) stays
        // inside the table!
        if (rowMaxX < seedMinX - 25.0 || rowMinX > seedMaxX + 25.0) {
          break;
        }

        if (isMultiColumnRow(nextRow)) {
          seedMinX = math.min(seedMinX, rowMinX);
          seedMaxX = math.max(seedMaxX, rowMaxX);
        }

        blockEnd++;
      }

      if (blockStart > 0 &&
          !rows[blockStart - 1].any((c) => c.item.highlighted)) {
        final prevRow = rows[blockStart - 1];
        final prevBottom = prevRow.map((e) => e.y2).reduce(math.max);
        final firstTop = rows[blockStart].map((e) => e.y1).reduce(math.min);
        final prevIsWideProse = prevRow.any((c) => c.renderedWidth > 430.0);
        if (!prevIsWideProse &&
            prevRow.length == 1 &&
            firstTop - prevBottom <= medianH * 1.6) {
          final candCell = prevRow.first;
          final candCenter = candCell.x + candCell.renderedWidth / 2;
          final alignsWithTable = rows
              .sublist(blockStart, blockEnd)
              .expand((row) => row)
              .any((cell) {
                final cCenter = cell.x + cell.renderedWidth / 2;
                return (candCell.x - cell.x).abs() <= 45.0 ||
                    (candCenter - cCenter).abs() <= 55.0;
              });
          if (alignsWithTable) {
            blockStart--;
          }
        }
      }

      final tableRows = rows.sublist(blockStart, blockEnd);
      if (tableRows.where(isMultiColumnRow).length < 2) {
        r = blockEnd;
        continue;
      }

      // Build column slots from multi-cell rows first.
      final colClusters = <_TableColumnCluster>[];
      final orderedRows = [...tableRows]
        ..sort((a, b) => b.length.compareTo(a.length));

      for (final row in orderedRows) {
        if (row.length < 2) continue;
        final usedClusterIndices = <int>{};
        for (final cell in row) {
          final cellLeft = cell.x;
          final cellRight = cell.x + cell.renderedWidth;
          final cellCenter = (cellLeft + cellRight) / 2;

          var bestIdx = -1;
          var bestScore = double.infinity;

          for (var cIdx = 0; cIdx < colClusters.length; cIdx++) {
            final col = colClusters[cIdx];
            final overlap =
                math.min(col.maxRight, cellRight) -
                math.max(col.minLeft, cellLeft);
            final leftDiff = (cellLeft - col.anchorLeft).abs();
            final centerDiff = (cellCenter - col.center).abs();

            final isCompanionInSameCol =
                usedClusterIndices.contains(cIdx) &&
                leftDiff <= 65.0 &&
                cell.text.length <= 4;
            if (usedClusterIndices.contains(cIdx) && !isCompanionInSameCol) {
              continue;
            }

            final matchesBand =
                overlap > 0 || leftDiff <= 46.0 || centerDiff <= 58.0;
            if (!matchesBand) continue;

            final score = overlap > 0
                ? -overlap
                : math.min(leftDiff, centerDiff * 0.85);
            if (score < bestScore) {
              bestScore = score;
              bestIdx = cIdx;
            }
          }

          if (bestIdx >= 0) {
            colClusters[bestIdx].add(cell);
            usedClusterIndices.add(bestIdx);
          } else {
            final created = _TableColumnCluster(cell);
            colClusters.add(created);
            usedClusterIndices.add(colClusters.length - 1);
          }
        }
      }

      // Only promote clusters backed by 2+ rows to real table columns (unless
      // the whole table only has 2 rows). This prevents a single inline ditto
      // mark (`"`) on one row from creating a fake 4th column and squishing
      // neighboring brand-name cells (`Rivotril Tablet`, `Xanor Tablet`, etc.).
      final validCols =
          colClusters
              .where(
                (c) =>
                    c.cells.length >= 2 ||
                    (tableRows.length <= 2 &&
                        c.cells.any((cell) => tableRows.first.contains(cell))),
              )
              .toList()
            ..sort((a, b) => a.anchorLeft.compareTo(b.anchorLeft));

      if (validCols.length < 2) {
        r = blockEnd;
        continue;
      }

      // Assign all remaining cells (single-cell rows like `500 mcg`, `1 mg`,
      // `30`, `70`, plus any dropped 1-cell inline marks like `"`) to their
      // true column using the midpoints between adjacent column LEFT edges.
      final colAnchorLefts = [for (final col in validCols) col.anchorLeft];
      final leftEdgeMidBoundaries = <double>[
        for (var cIdx = 0; cIdx < colAnchorLefts.length - 1; cIdx++)
          (colAnchorLefts[cIdx] + colAnchorLefts[cIdx + 1]) / 2,
      ];

      int resolveColumnByLeftEdge(double x) {
        for (var cIdx = 0; cIdx < leftEdgeMidBoundaries.length; cIdx++) {
          if (x < leftEdgeMidBoundaries[cIdx]) {
            return cIdx;
          }
        }
        return colAnchorLefts.length - 1;
      }

      final assignedCells = <int>{
        for (final col in validCols)
          for (final cell in col.cells) cell.item.lineIndex,
      };
      for (final row in tableRows) {
        for (final cell in row) {
          if (assignedCells.contains(cell.item.lineIndex)) continue;
          final targetColIdx = resolveColumnByLeftEdge(cell.x);
          validCols[targetColIdx].add(cell);
          assignedCells.add(cell.item.lineIndex);
        }
      }

      // Snap only the leftmost cell per column on each row to the column's
      // left edge, preserving companion tokens (like `MG` next to `40` or `"`
      // next to `Stilnox`).
      final colLefts = <double>[];
      final colSets = <Set<_DraftTextLayout>>[];
      for (final col in validCols) {
        final targetX = col.anchorLeft;
        colLefts.add(targetX);

        final colSet = col.cells.toSet();
        colSets.add(colSet);
        for (final row in tableRows) {
          final rowColCells = [
            for (final cell in row)
              if (colSet.contains(cell)) cell,
          ]..sort((a, b) => a.x.compareTo(b.x));
          if (rowColCells.isNotEmpty) {
            rowColCells.first.x = targetX;
          }
        }
      }

      // Enforce per-column max width so wide cells never spill into Col c+1.
      for (var cIdx = 0; cIdx < validCols.length; cIdx++) {
        final colMaxRight = (cIdx + 1 < colLefts.length)
            ? colLefts[cIdx + 1] - 18.0
            : 990.0;
        for (final cell in validCols[cIdx].cells) {
          final maxCellW = math.max(16.0, colMaxRight - cell.x);
          if (cell.renderedWidth > maxCellW) {
            final fittedFont = (maxCellW / cell.estimatedWidthEm).clamp(
              3.0,
              cell.fontSize,
            );
            cell.fontSize = fittedFont;
            final fittedW = cell.estimatedWidthEm * fittedFont;
            if (fittedW <= maxCellW + 0.5) {
              cell.boxWidth = fittedW;
              cell.constrainWidth = false;
            } else {
              cell.boxWidth = maxWOr(maxCellW);
              cell.constrainWidth = true;
            }
          }
        }
      }

      Set<int> occupiedCols(List<_DraftTextLayout> row) => {
        for (var cIdx = 0; cIdx < colSets.length; cIdx++)
          if (row.any(colSets[cIdx].contains)) cIdx,
      };

      final tableOrigTopY = tableRows.first.map((c) => c.y1).reduce(math.min);
      final tableOrigBottomY = tableRows.last.map((c) => c.y2).reduce(math.max);

      final origRowBounds = [
        for (final row in tableRows)
          (
            y1: row.map((c) => c.y1).reduce(math.min),
            y2: row.map((c) => c.y2).reduce(math.max),
          ),
      ];

      final existingHorizontalRules = laidOutMarks
          .where(
            (m) =>
                m.item.kind == 'rule' &&
                (m.x2 - m.x1) > (m.y2 - m.y1) &&
                m.y1 >= tableOrigTopY - medianH &&
                m.y2 <= tableOrigBottomY + medianH,
          )
          .toList();

      final hasExistingVerticalRules = laidOutMarks.any(
        (m) =>
            m.item.kind == 'rule' &&
            (m.y2 - m.y1) > (m.x2 - m.x1) &&
            m.y1 >= tableOrigTopY - medianH &&
            m.y2 <= tableOrigBottomY + medianH,
      );

      final firstRowHasDigits = tableRows.first.any(
        (c) => _hasDigit.hasMatch(c.text),
      );
      final hasHeaderRow =
          isMultiColumnRow(tableRows.first) &&
          !firstRowHasDigits &&
          occupiedCols(tableRows.first).contains(0);

      final dataRows = hasHeaderRow ? tableRows.sublist(1) : tableRows;
      final multiColDataRows = dataRows.where(isMultiColumnRow).toList();
      final col0IsSparse = multiColDataRows.any(
        (row) => !occupiedCols(row).contains(0),
      );

      // Identify which rows start a new table record vs. continue an open one.
      final recordStartRowIndices = <int>[
        if (hasHeaderRow && tableRows.length > 1) 1,
      ];
      final scanStart = hasHeaderRow ? 2 : 1;
      for (var i = scanStart; i < tableRows.length; i++) {
        final currRow = tableRows[i];
        final prevRow = tableRows[i - 1];
        final currCols = occupiedCols(currRow);
        final prevCols = occupiedCols(prevRow);

        if (currRow.any((c) => c.item.continuation)) {
          continue;
        }

        if (currCols.contains(0)) {
          // Every row starting in Column 0 (`Vini Rectificatus`, `Alum | Tawas`,
          // `Chloruru de Cal`, `Zolpidem`) starts a new record unless explicitly
          // flagged `"cont": 1` or written in lowercase as a continuation word.
          final firstWord = currRow.first.text;
          final startsLowercase =
              firstWord.isNotEmpty &&
              firstWord[0].toLowerCase() == firstWord[0] &&
              firstWord[0].toUpperCase() != firstWord[0];
          if (!startsLowercase) {
            recordStartRowIndices.add(i);
          }
        } else {
          // Column 0 is empty on `currRow`: start a new record if `currRow`
          // populates a column that was ALREADY filled on `prevRow` (e.g.,
          // stacked doses `.5 mg`, `1 mg`, `500 mcg` in Col 2), or if `prevRow`
          // also had blank Col 0 and wasn't just filling disjoint columns of the
          // same parent record.
          final repeatsOccupiedCol = currCols
              .intersection(prevCols)
              .isNotEmpty;
          if (repeatsOccupiedCol) {
            recordStartRowIndices.add(i);
          }
        }
      }

      // Add compact, consistent vertical breathing room inside the table.
      final rowShifts = List<double>.filled(tableRows.length, 0.0);
      var cumShiftY = 0.0;
      for (var i = 0; i < tableRows.length; i++) {
        if (hasHeaderRow && i == 1) {
          cumShiftY += medianH * 0.28;
        } else if (i >= 1 && recordStartRowIndices.contains(i)) {
          cumShiftY += medianH * 0.18;
        } else if (i >= 1) {
          cumShiftY += medianH * 0.04;
        }

        rowShifts[i] = cumShiftY;
        if (cumShiftY > 0) {
          for (final cell in tableRows[i]) {
            cell.shiftY(cumShiftY);
          }
        }
      }

      final postTableShiftY = cumShiftY + medianH * 0.24;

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

      final tableCells = [for (final col in validCols) ...col.cells];
      final tableMinX = math.max(
        0.0,
        tableCells.map((c) => c.x).reduce(math.min) - 8.0,
      );
      final tableMaxX = math.min(
        1000.0,
        tableCells.map((c) => c.x + c.renderedWidth).reduce(math.max) + 10.0,
      );

      final tableTopY = tableRows.first.map((c) => c.y1).reduce(math.min) - 4.0;
      final tableBottomY =
          tableRows.last.map((c) => c.y2).reduce(math.max) + medianH * 0.18;

      bool hasHorizontalRuleNear(double y) => laidOutMarks.any(
        (m) =>
            m.item.kind == 'rule' &&
            (m.x2 - m.x1) > (m.y2 - m.y1) &&
            ((m.y1 + m.y2) / 2 - y).abs() <= medianH * 0.25,
      );

      final headerBottom = tableRows[0].map((c) => c.y2).reduce(math.max);
      final hasDrawnHeaderRule =
          hasHeaderRow &&
          existingHorizontalRules.any((m) {
            final ry = (m.y1 + m.y2) / 2;
            return (ry - headerBottom).abs() <= medianH * 0.45;
          });
      final bodyDrawnRulesCount = existingHorizontalRules.where((m) {
        if (!hasHeaderRow) return true;
        return (m.y1 + m.y2) / 2 > headerBottom + medianH * 0.45;
      }).length;
      final isSmallTBarTable =
          hasDrawnHeaderRule &&
          bodyDrawnRulesCount == 0 &&
          !col0IsSparse &&
          dataRows.length <= 6;

      for (final recIdx in recordStartRowIndices) {
        final isHeaderDivider = hasHeaderRow && recIdx == 1;
        if (isSmallTBarTable && !isHeaderDivider) {
          continue;
        }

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

      if (!hasExistingVerticalRules) {
        for (var cIdx = 0; cIdx < validCols.length - 1; cIdx++) {
          final leftColMaxRight = validCols[cIdx].cells
              .map((c) => c.x + c.renderedWidth)
              .reduce(math.max);
          final rightColMinLeft = colLefts[cIdx + 1];
          if (rightColMinLeft - leftColMaxRight >= 12.0) {
            final dividerX = (leftColMaxRight + rightColMinLeft) / 2;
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
      }

      if (blockStart > 0 &&
          rows[blockStart - 1].length == 1 &&
          rows[blockStart - 1].first.item.highlighted) {
        final banner = rows[blockStart - 1].first;
        final bannerBottom = banner.baselineY + banner.fontSize * 0.25;
        if (tableTopY - bannerBottom <= medianH * 1.6) {
          final tableCenterX = (tableMinX + tableMaxX) / 2;
          final centeredX = tableCenterX - banner.renderedWidth / 2;
          if (centeredX >= 10.0 &&
              centeredX + banner.renderedWidth <= 990.0) {
            banner.x = centeredX;
          }
        }
      }

      r = blockEnd;
    }

    return synthetic;
  }

  static double maxWOr(double v) => math.max(4.0, v);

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

class _TableColumnCluster {
  _TableColumnCluster(this.firstCell)
    : cells = [firstCell],
      minLeft = firstCell.x,
      maxRight = firstCell.x + firstCell.renderedWidth;

  final _DraftTextLayout firstCell;
  final List<_DraftTextLayout> cells;
  double minLeft;
  double maxRight;

  double get center => (minLeft + maxRight) / 2;

  double get anchorLeft {
    final sortedXs = [for (final c in cells) c.x]..sort();
    return sortedXs[sortedXs.length ~/ 4];
  }

  void add(_DraftTextLayout cell) {
    cells.add(cell);
    if (cell.x < minLeft) minLeft = cell.x;
    final right = cell.x + cell.renderedWidth;
    if (right > maxRight) maxRight = right;
  }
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
