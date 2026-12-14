import 'dart:convert';
import 'dart:math';

/// The model reports every box on a 0-1000 grid relative to the whole image.
const _boxScale = 1000.0;

/// Characters that fit across one page width in the output. Handwriting on the
/// sample pages runs about 10 box units per character, so ~100 columns keeps
/// the width of a line in the text close to its width on the page.
const _defaultColumns = 100;

/// Two segments belong to the same row when their vertical centers are within
/// this fraction of the median line height. Scales with the handwriting size
/// instead of a fixed pixel slack.
const _rowToleranceFactor = 0.5;

/// Floor for the row tolerance, so degenerate boxes (height 0) still group.
const _minRowTolerance = 1.0;

/// A vertical gap larger than this fraction of the median line height becomes
/// a blank line, so section breaks survive.
const _paragraphGapFactor = 0.6;

/// Drawn on every row a bracket mark spans.
const _bracketGlyph = '│';

/// Used when a segment would start before the previous one has ended, so the
/// two never fuse into one word.
const _segmentSeparator = '  ';

const _codeFence = '```';

/// An underline belongs to a text line when it overlaps at least this share of
/// the narrower of the two boxes horizontally.
const _underlineMinOverlap = 0.5;

/// An underline belongs to a text line only when its center is no further
/// below the line's bottom edge than this fraction of the median line height.
const _underlineReachFactor = 1.0;

// Markdown rendering. Each constant is one decision about how a flag on the
// page is shown, so they are easy to change if the viewer lacks support.

/// Highlighted with a marker on the page.
const _highlightMark = '**';

/// Crossed out. GFM strikethrough: needs a viewer that supports it.
const _strikeMark = '~~';

/// Circled or boxed on the page.
const _circleMark = '_';

/// Underlined on the page. Inline HTML: needs a viewer that renders it, or the
/// tags show up literally.
const _underlineOpen = '<u>';
const _underlineClose = '</u>';

/// Appended after a line the model read but was not confident about. Plain
/// ASCII with no Markdown meaning, so it never changes how the text parses.
const _uncertainMark = ' {?}';

/// Between two text segments that sit on the same row.
const _markdownSegmentSeparator = ' · ';

/// CommonMark hard line break: two trailing spaces before the newline.
const _hardBreak = '  \n';
const _paragraphBreak = '\n\n';

/// Characters that start Markdown inline syntax anywhere in a line.
final _inlineSpecials = RegExp(r'[\\`*_\[\]<>|~&]');

/// Characters that start a block (heading, list item, thematic break, setext
/// underline) when they begin a line.
final _blockStarts = RegExp(r'^[#+\-=]');

/// "1." or "1)" at the start of a line starts an ordered list.
final _orderedListStart = RegExp(r'^(\d{1,9})([.)])');

/// How [layoutToText] wraps its result.
enum OcrTextFence {
  /// Inside a Markdown code block, so a Markdown viewer keeps the spacing.
  /// `**` highlight markers show up literally in this mode.
  fenced,

  /// Bare text, for plain viewers and for feeding other tools.
  plain,
}

/// How [layoutToMarkdown] separates consecutive handwritten lines.
enum OcrMarkdownBreak {
  /// Two trailing spaces: lines stay in one paragraph.
  hardBreak,

  /// A blank line after every line. Use it if the viewer ignores hard breaks.
  paragraph,
}

/// What a box on the page is. Mirrors the model's `k` field.
enum OcrKind { text, bracket, underline, circle }

/// Ink color reported by the model, only when it differs from the page's main
/// ink. Mirrors the `c` field.
enum OcrInk { red, blue, green, pencil, other }

OcrKind? _parseKind(Object? raw) => switch (raw) {
  null || 'text' => OcrKind.text, // old prompt emitted "k":"text" explicitly
  'bracket' => OcrKind.bracket,
  'underline' => OcrKind.underline,
  'circle' => OcrKind.circle,
  _ => null,
};

OcrInk? _parseInk(Object? raw) => switch (raw) {
  'red' => OcrInk.red,
  'blue' => OcrInk.blue,
  'green' => OcrInk.green,
  'pencil' => OcrInk.pencil,
  'other' => OcrInk.other,
  _ => null,
};

class OcrLine {
  OcrLine(
    this.text,
    this.top,
    this.left,
    this.bottom,
    this.right, {
    this.kind = OcrKind.text,
    this.highlighted = false,
    this.struck = false,
    this.uncertain = false,
    this.ink,
  });

  final String text;
  final double top, left, bottom, right;
  final OcrKind kind;
  final bool highlighted, struck, uncertain;
  final OcrInk? ink;

  bool get isBracket => kind == OcrKind.bracket;
  double get midY => (top + bottom) / 2;
  String get md => highlighted ? '**$text**' : text;

  static OcrLine? tryParse(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      // An unknown kind is dropped instead of being read as empty text.
      final kind = _parseKind(j['k']);
      if (kind == null) return null;
      final b = (j['b'] as List).map((e) => (e as num).toDouble()).toList();
      return OcrLine(
        j['t'] as String? ?? '',
        b[0],
        b[1],
        b[2],
        b[3],
        kind: kind,
        highlighted: j['h'] == 1,
        struck: j['s'] == 1,
        uncertain: j['u'] == 1,
        ink: _parseInk(j['c']),
      );
    } catch (_) {
      return null; // incomplete or malformed line: skip
    }
  }
}

List<OcrLine> parseOcrLines(String raw) => raw
    .split('\n')
    .map((l) => l.trim())
    .where((l) => l.startsWith('{'))
    .map(OcrLine.tryParse)
    .whereType<OcrLine>()
    .toList();

class _Segment {
  _Segment(this.left, this.text);
  final double left;
  final String text;
}

class _Row {
  _Row(OcrLine first) : items = [first], _sumY = first.midY;

  final List<OcrLine> items;
  final List<double> bracketXs = [];
  double _sumY;

  double get meanY => _sumY / items.length;
  double get top => items.map((l) => l.top).reduce(min);
  double get bottom => items.map((l) => l.bottom).reduce(max);

  void add(OcrLine l) {
    items.add(l);
    _sumY += l.midY;
  }
}

double _medianHeight(List<OcrLine> lines) {
  final heights = lines.map((l) => l.bottom - l.top).toList()..sort();
  return heights[heights.length ~/ 2];
}

/// Groups text into rows by vertical position, top to bottom.
List<_Row> _clusterRows(List<OcrLine> text, double tolerance) {
  final sorted = [...text]..sort((a, b) => a.midY.compareTo(b.midY));
  final rows = <_Row>[];
  for (final l in sorted) {
    if (rows.isNotEmpty && (l.midY - rows.last.meanY).abs() <= tolerance) {
      rows.last.add(l);
    } else {
      rows.add(_Row(l));
    }
  }
  return rows;
}

/// A bracket is drawn on every row it spans. Brackets never move text, so a
/// bracket the model missed only loses its mark.
void _attachBrackets(
  Iterable<OcrLine> brackets,
  List<_Row> rows,
  double tolerance,
) {
  for (final b in brackets) {
    final x = (b.left + b.right) / 2;
    for (final row in rows) {
      if (row.meanY >= b.top - tolerance && row.meanY <= b.bottom + tolerance) {
        row.bracketXs.add(x);
      }
    }
  }
}

String _renderRow(_Row row, int columns) {
  final segments = <_Segment>[
    for (final l in row.items) _Segment(l.left, l.md),
    for (final x in row.bracketXs) _Segment(x, _bracketGlyph),
  ]..sort((a, b) => a.left.compareTo(b.left));

  final line = StringBuffer();
  for (final s in segments) {
    final column = max(0, (s.left / _boxScale * columns).round());
    if (line.isNotEmpty && line.length >= column) {
      line.write(_segmentSeparator);
    } else {
      line.write(' ' * (column - line.length));
    }
    line.write(s.text);
  }
  return line.toString().trimRight();
}

/// Lays the lines out as text: each segment sits at a column proportional to
/// its x position, on the row it occupies vertically, and brackets are drawn
/// as `│` down the rows they span. Nothing is inferred (no tables, no cells),
/// so a missed bracket cannot reshuffle the text around it.
String layoutToText(
  List<OcrLine> all, {
  int columns = _defaultColumns,
  OcrTextFence fence = OcrTextFence.fenced,
}) {
  final text = all.where((l) => l.kind == OcrKind.text).toList();
  if (text.isEmpty) return '';

  final median = _medianHeight(text);
  final tolerance = max(median * _rowToleranceFactor, _minRowTolerance);
  final paragraphGap = median * _paragraphGapFactor;

  final rows = _clusterRows(text, tolerance);
  _attachBrackets(all.where((l) => l.isBracket), rows, tolerance);

  final out = StringBuffer();
  double? previousBottom;
  for (final row in rows) {
    if (previousBottom != null && row.top - previousBottom > paragraphGap) {
      out.writeln();
    }
    previousBottom = row.bottom;
    out.writeln(_renderRow(row, columns));
  }

  final body = out.toString().trimRight();
  return switch (fence) {
    OcrTextFence.fenced => '$_codeFence\n$body\n$_codeFence',
    OcrTextFence.plain => body,
  };
}

// ---------------------------------------------------------------------------
// Markdown
// ---------------------------------------------------------------------------

enum _TokenKind { text, bracket }

class _Token {
  _Token(this.left, this.text, this.kind);
  final double left;
  final String text;
  final _TokenKind kind;
}

/// Which text lines a drawn underline or circle applies to.
class _Decorations {
  final Set<OcrLine> underlined = {};
  final Set<OcrLine> circled = {};
}

/// Attaches underline and circle marks to the text lines they touch. A mark
/// that touches nothing is ignored: no evidence, no markup.
_Decorations _findDecorations(
  List<OcrLine> all,
  List<OcrLine> text,
  double median,
  double tolerance,
) {
  final out = _Decorations();

  for (final m in all.where((l) => l.kind == OcrKind.underline)) {
    final distanceByLine = <OcrLine, double>{};
    for (final l in text) {
      final overlap = min(l.right, m.right) - max(l.left, m.left);
      final narrower = min(l.right - l.left, m.right - m.left);
      final isBelowLineCenter = m.midY > l.midY;
      final isWithinReach = m.midY - l.bottom <= median * _underlineReachFactor;
      if (narrower > 0 &&
          overlap >= narrower * _underlineMinOverlap &&
          isBelowLineCenter &&
          isWithinReach) {
        distanceByLine[l] = (m.midY - l.bottom).abs();
      }
    }
    if (distanceByLine.isEmpty) continue;
    // Only the nearest row: a stroke under line 2 must not mark line 1 too.
    final nearest = distanceByLine.values.reduce(min);
    for (final e in distanceByLine.entries) {
      if (e.value <= nearest + tolerance) out.underlined.add(e.key);
    }
  }

  for (final c in all.where((l) => l.kind == OcrKind.circle)) {
    for (final l in text) {
      final centerX = (l.left + l.right) / 2;
      if (centerX >= c.left - tolerance &&
          centerX <= c.right + tolerance &&
          l.midY >= c.top - tolerance &&
          l.midY <= c.bottom + tolerance) {
        out.circled.add(l);
      }
    }
  }

  return out;
}

/// Makes handwritten text show up as written. Without this a line that starts
/// with `*` becomes a list item, `---` a rule, `1.` a numbered list and
/// `_x_` italics, none of which the writer meant. Escaping wherever the
/// character appears is harmless: an escaped punctuation mark always renders
/// as itself.
String _escapeMarkdown(String s) {
  var out = s.replaceAllMapped(_inlineSpecials, (m) => '\\${m[0]}');
  out = out.replaceFirstMapped(_blockStarts, (m) => '\\${m[0]}');
  out = out.replaceFirstMapped(_orderedListStart, (m) => '${m[1]}\\${m[2]}');
  return out;
}

String _markdownFor(OcrLine l, _Decorations d) {
  // Emphasis markers next to whitespace stop being markers, so trim first.
  var s = _escapeMarkdown(l.text.trim());
  if (l.struck) s = '$_strikeMark$s$_strikeMark';
  if (d.underlined.contains(l)) s = '$_underlineOpen$s$_underlineClose';
  if (l.highlighted) s = '$_highlightMark$s$_highlightMark';
  if (d.circled.contains(l)) s = '$_circleMark$s$_circleMark';
  if (l.uncertain) s = '$s$_uncertainMark';
  return s;
}

String _markdownRow(_Row row, _Decorations d) {
  final tokens = <_Token>[
    for (final l in row.items)
      _Token(l.left, _markdownFor(l, d), _TokenKind.text),
    for (final x in row.bracketXs) _Token(x, _bracketGlyph, _TokenKind.bracket),
  ]..sort((a, b) => a.left.compareTo(b.left));

  final out = StringBuffer();
  _TokenKind? previous;
  for (final t in tokens) {
    if (previous != null) {
      final bothText = previous == _TokenKind.text && t.kind == _TokenKind.text;
      out.write(bothText ? _markdownSegmentSeparator : ' ');
    }
    out.write(t.text);
    previous = t.kind;
  }
  return out.toString();
}

/// Markdown that states only what the model reported. Rows come from vertical
/// position, segments on one row stay on one line in left-to-right order, and
/// brackets show as `│`. Nothing is guessed: no tables, headings, lists or
/// groups. Flags map to inline marks: highlight, strike-through, underline and
/// circle (matched by geometry), and `{?}` after lines the model was unsure
/// about. Ink color has no Markdown form and is not shown.
String layoutToMarkdown(
  List<OcrLine> all, {
  OcrMarkdownBreak lineBreak = OcrMarkdownBreak.hardBreak,
}) {
  final text = all
      .where((l) => l.kind == OcrKind.text && l.text.trim().isNotEmpty)
      .toList();
  if (text.isEmpty) return '';

  final median = _medianHeight(text);
  final tolerance = max(median * _rowToleranceFactor, _minRowTolerance);
  final paragraphGap = median * _paragraphGapFactor;

  final rows = _clusterRows(text, tolerance);
  _attachBrackets(all.where((l) => l.isBracket), rows, tolerance);
  final decorations = _findDecorations(all, text, median, tolerance);

  final lineSeparator = switch (lineBreak) {
    OcrMarkdownBreak.hardBreak => _hardBreak,
    OcrMarkdownBreak.paragraph => _paragraphBreak,
  };

  final out = StringBuffer();
  double? previousBottom;
  for (final row in rows) {
    if (previousBottom != null) {
      out.write(
        row.top - previousBottom > paragraphGap
            ? _paragraphBreak
            : lineSeparator,
      );
    }
    previousBottom = row.bottom;
    out.write(_markdownRow(row, decorations));
  }
  return out.toString();
}
