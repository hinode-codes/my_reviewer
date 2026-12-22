import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/math_text.dart';

class QuizPromptText extends StatelessWidget {
  const QuizPromptText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow,
    this.filledBlanks,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  /// When non-null, replaces `___` (3+ underscores outside math delimiters)
  /// with highlighted answer pills in reading order (for flashcard backs).
  final List<String>? filledBlanks;

  static final RegExp _tableSeparatorPattern = RegExp(
    r'^\s*\|?\s*:?-{1,}:?\s*(\|\s*:?-{1,}:?\s*)+\|?\s*$',
  );
  static final RegExp _singleColumnSeparatorPattern = RegExp(
    r'^\s*\|\s*:?-{1,}:?\s*\|\s*$',
  );
  static final RegExp _blankPattern = RegExp(r'_{3,}');
  static final RegExp _edgeNewlines = RegExp(r'^\r?\n+|\r?\n+$');

  @override
  Widget build(BuildContext context) {
    final hasPipe = text.contains('|');
    final hasInlineSyntax =
        text.contains('*') || text.contains('`') || text.contains('__');
    final shouldFillBlanks =
        filledBlanks != null &&
        filledBlanks!.isNotEmpty &&
        _blankPattern.hasMatch(text);

    if (!hasPipe && !hasInlineSyntax && !shouldFillBlanks) {
      return MathText(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final blocks = hasPipe
        ? _parseBlocks(text)
        : <_PromptBlock>[_PromptTextBlock(text)];
    final hasTable = blocks.any((b) => b is _PromptTableBlock);

    if (!hasTable && !hasInlineSyntax && !shouldFillBlanks) {
      return MathText(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
    final colorScheme = Theme.of(context).colorScheme;
    final cursor = _BlankCursor(filledBlanks);

    if (!hasTable) {
      return _buildTextSegment(
        text,
        style: effectiveStyle,
        align: textAlign,
        colorScheme: colorScheme,
        cursor: cursor,
        allowBlockScroll: true,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final crossAxis = switch (textAlign) {
      TextAlign.center => CrossAxisAlignment.center,
      TextAlign.end || TextAlign.right => CrossAxisAlignment.end,
      _ => CrossAxisAlignment.start,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxis,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          switch (blocks[i]) {
            _PromptTextBlock(:final value) => _buildTextSegment(
              value,
              style: effectiveStyle,
              align: textAlign,
              colorScheme: colorScheme,
              cursor: cursor,
              allowBlockScroll: true,
            ),
            _PromptTableBlock(:final rows) => _buildTable(
              rows,
              style: effectiveStyle,
              colorScheme: colorScheme,
              cursor: cursor,
            ),
          },
        ],
      ],
    );
  }

  Widget _buildTable(
    List<List<_PromptTableCell>> rows, {
    required TextStyle style,
    required ColorScheme colorScheme,
    required _BlankCursor cursor,
  }) {
    final columnCount = rows.fold<int>(
      0,
      (maxCols, row) => row.length > maxCols ? row.length : maxCols,
    );
    if (columnCount == 0) return const SizedBox.shrink();

    final baseColor = style.color ?? colorScheme.onSurface;
    final borderColor = baseColor.withValues(alpha: 0.25);
    final headerBgColor = baseColor.withValues(alpha: 0.08);
    final cellStyle = style.copyWith(fontWeight: FontWeight.w500);
    final headerStyle = style.copyWith(fontWeight: FontWeight.w700);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder.all(color: borderColor, width: 1),
        children: [
          for (final row in rows)
            () {
              final isHeaderRow = row.isNotEmpty && row.first.isHeader;
              return TableRow(
                decoration: isHeaderRow
                    ? BoxDecoration(color: headerBgColor)
                    : null,
                children: [
                  for (var col = 0; col < columnCount; col++)
                    () {
                      final cell = col < row.length
                          ? row[col]
                          : const _PromptTableCell(
                              text: '',
                              align: TextAlign.start,
                              isHeader: false,
                            );
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            maxWidth: 240,
                          ),
                          child: _buildTextSegment(
                            cell.text,
                            style: cell.isHeader ? headerStyle : cellStyle,
                            align: cell.align,
                            colorScheme: colorScheme,
                            cursor: cursor,
                            allowBlockScroll: false,
                          ),
                        ),
                      );
                    }(),
                ],
              );
            }(),
        ],
      ),
    );
  }

  Widget _buildTextSegment(
    String value, {
    required TextStyle style,
    required TextAlign align,
    required ColorScheme colorScheme,
    required _BlankCursor cursor,
    required bool allowBlockScroll,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    final hasInlineSyntax =
        value.contains('*') || value.contains('`') || value.contains('__');
    final needsBlankFill = cursor.hasRemaining && _blankPattern.hasMatch(value);

    if (!hasInlineSyntax && !needsBlankFill) {
      return MathText(
        value,
        style: style,
        textAlign: align,
        allowBlockScroll: allowBlockScroll,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final mathMatches = MathText.mathPattern.allMatches(value).toList();

    // Split top-level display math into scrollable rows when outside tables.
    if (allowBlockScroll && mathMatches.any(_isBlockMathMatch)) {
      final children = <Widget>[];
      var lastEnd = 0;
      var scanPos = 0;
      var starPairs = 0;
      var splitAny = false;

      for (final m in mathMatches) {
        if (!_isBlockMathMatch(m)) continue;
        final segmentBefore = value
            .substring(scanPos, m.start)
            .replaceAll(MathText.mathPattern, '');
        starPairs += '**'.allMatches(segmentBefore).length;
        scanPos = m.end;

        if (starPairs.isEven) {
          final chunk = value
              .substring(lastEnd, m.start)
              .replaceAll(_edgeNewlines, '');
          if (chunk.trim().isNotEmpty) {
            children.add(
              _buildInlineRichText(
                chunk,
                style: style,
                align: align,
                colorScheme: colorScheme,
                cursor: cursor,
              ),
            );
          }
          children.add(
            MathText(
              m.group(0)!,
              style: style,
              textAlign: align,
              allowBlockScroll: true,
            ),
          );
          lastEnd = m.end;
          splitAny = true;
        }
      }

      if (splitAny) {
        final tail = value.substring(lastEnd).replaceAll(_edgeNewlines, '');
        if (tail.trim().isNotEmpty) {
          children.add(
            _buildInlineRichText(
              tail,
              style: style,
              align: align,
              colorScheme: colorScheme,
              cursor: cursor,
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: switch (align) {
            TextAlign.center => CrossAxisAlignment.center,
            TextAlign.end || TextAlign.right => CrossAxisAlignment.end,
            _ => CrossAxisAlignment.start,
          },
          children: children,
        );
      }
    }

    return _buildInlineRichText(
      value,
      mathMatches: mathMatches,
      style: style,
      align: align,
      colorScheme: colorScheme,
      cursor: cursor,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  Widget _buildInlineRichText(
    String value, {
    List<RegExpMatch>? mathMatches,
    required TextStyle style,
    required TextAlign align,
    required ColorScheme colorScheme,
    required _BlankCursor cursor,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    final resolvedMath =
        mathMatches ?? MathText.mathPattern.allMatches(value).toList();
    final mathByStart = <int, RegExpMatch>{
      for (final m in resolvedMath) m.start: m,
    };
    final spans = <InlineSpan>[];

    _parseInlineRange(
      source: value,
      start: 0,
      end: value.length,
      mathByStart: mathByStart,
      baseStyle: style,
      colorScheme: colorScheme,
      cursor: cursor,
      isBold: false,
      isItalic: false,
      out: spans,
    );

    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }

  static bool _isBlockMathMatch(RegExpMatch match) {
    final raw = match.group(0)!;
    return raw.startsWith(r'$$') || raw.startsWith(r'\[');
  }

  static TextStyle _resolveStyle(
    TextStyle baseStyle, {
    required bool isBold,
    required bool isItalic,
  }) {
    if (!isBold && !isItalic) return baseStyle;
    return baseStyle.copyWith(
      fontWeight: isBold ? FontWeight.w700 : baseStyle.fontWeight,
      fontStyle: isItalic ? FontStyle.italic : baseStyle.fontStyle,
    );
  }

  static bool _isWhitespace(int codeUnit) =>
      codeUnit == 0x20 ||
      codeUnit == 0x09 ||
      codeUnit == 0x0A ||
      codeUnit == 0x0D;

  static bool _isWordChar(int codeUnit) =>
      (codeUnit >= 0x30 && codeUnit <= 0x39) ||
      (codeUnit >= 0x41 && codeUnit <= 0x5A) ||
      (codeUnit >= 0x61 && codeUnit <= 0x7A);

  static int _countRun(
    String source,
    int from,
    int end,
    int codeUnit,
    Map<int, RegExpMatch> mathByStart,
  ) {
    var count = 0;
    while (from + count < end &&
        !mathByStart.containsKey(from + count) &&
        source.codeUnitAt(from + count) == codeUnit) {
      count++;
    }
    return count;
  }

  static int _findClosingCodeSpan(
    String source, {
    required int from,
    required int end,
    required int runLen,
    required Map<int, RegExpMatch> mathByStart,
  }) {
    var j = from;
    while (j < end) {
      final mathMatch = mathByStart[j];
      if (mathMatch != null && mathMatch.end <= end) {
        j = mathMatch.end;
        continue;
      }
      if (source.codeUnitAt(j) == 0x60) {
        final foundLen = _countRun(source, j, end, 0x60, mathByStart);
        if (foundLen == runLen) return j;
        j += foundLen;
        continue;
      }
      j++;
    }
    return -1;
  }

  static int _findClosingStars(
    String source, {
    required int from,
    required int end,
    required int count,
    required Map<int, RegExpMatch> mathByStart,
  }) {
    var j = from;
    while (j < end) {
      final mathMatch = mathByStart[j];
      if (mathMatch != null && mathMatch.end <= end) {
        j = mathMatch.end;
        continue;
      }
      if (source.codeUnitAt(j) == 0x60) {
        final tickLen = _countRun(source, j, end, 0x60, mathByStart);
        final codeClose = _findClosingCodeSpan(
          source,
          from: j + tickLen,
          end: end,
          runLen: tickLen,
          mathByStart: mathByStart,
        );
        j = codeClose != -1 ? codeClose + tickLen : j + tickLen;
        continue;
      }
      if (source.codeUnitAt(j) == 0x2A) {
        final runLen = _countRun(source, j, end, 0x2A, mathByStart);
        final matches = count == 2 ? runLen >= 2 : runLen.isOdd;
        if (matches) {
          final close = j + runLen - count;
          if (close > from && !_isWhitespace(source.codeUnitAt(close - 1))) {
            return close;
          }
        }
        j += runLen;
        continue;
      }
      j++;
    }
    return -1;
  }

  static int _findClosingDoubleUnderscore(
    String source, {
    required int from,
    required int end,
    required Map<int, RegExpMatch> mathByStart,
  }) {
    var j = from;
    while (j < end) {
      final mathMatch = mathByStart[j];
      if (mathMatch != null && mathMatch.end <= end) {
        j = mathMatch.end;
        continue;
      }
      if (source.codeUnitAt(j) == 0x60) {
        final tickLen = _countRun(source, j, end, 0x60, mathByStart);
        final codeClose = _findClosingCodeSpan(
          source,
          from: j + tickLen,
          end: end,
          runLen: tickLen,
          mathByStart: mathByStart,
        );
        j = codeClose != -1 ? codeClose + tickLen : j + tickLen;
        continue;
      }
      if (source.codeUnitAt(j) == 0x5F) {
        final runLen = _countRun(source, j, end, 0x5F, mathByStart);
        if (runLen == 2 &&
            j > from &&
            !_isWhitespace(source.codeUnitAt(j - 1)) &&
            (j + 2 >= end || !_isWordChar(source.codeUnitAt(j + 2)))) {
          return j;
        }
        j += runLen;
        continue;
      }
      j++;
    }
    return -1;
  }

  static void _parseInlineRange({
    required String source,
    required int start,
    required int end,
    required Map<int, RegExpMatch> mathByStart,
    required TextStyle baseStyle,
    required ColorScheme colorScheme,
    required _BlankCursor cursor,
    required bool isBold,
    required bool isItalic,
    required List<InlineSpan> out,
  }) {
    final currentStyle = _resolveStyle(
      baseStyle,
      isBold: isBold,
      isItalic: isItalic,
    );
    final plainBuffer = StringBuffer();

    void flushPlain() {
      if (plainBuffer.isEmpty) return;
      out.add(
        TextSpan(
          text: plainBuffer.toString(),
          style: (isBold || isItalic) ? currentStyle : null,
        ),
      );
      plainBuffer.clear();
    }

    var i = start;
    while (i < end) {
      final mathMatch = mathByStart[i];
      if (mathMatch != null && mathMatch.end <= end) {
        final rawMath = mathMatch.group(0)!;
        if (rawMath == r'\$') {
          plainBuffer.write(r'$');
        } else {
          flushPlain();
          out.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: MathText(
                rawMath,
                style: currentStyle,
                allowBlockScroll: false,
              ),
            ),
          );
        }
        i = mathMatch.end;
        continue;
      }

      final ch = source.codeUnitAt(i);

      if (ch == 0x60) {
        final runLen = _countRun(source, i, end, 0x60, mathByStart);
        final close = _findClosingCodeSpan(
          source,
          from: i + runLen,
          end: end,
          runLen: runLen,
          mathByStart: mathByStart,
        );
        if (close != -1) {
          flushPlain();
          var code = source.substring(i + runLen, close);
          if (code.length >= 2 &&
              code.startsWith(' ') &&
              code.endsWith(' ') &&
              code.trim().isNotEmpty) {
            code = code.substring(1, code.length - 1);
          }
          out.add(
            TextSpan(
              text: code,
              style: currentStyle.copyWith(
                fontFamily: 'monospace',
                backgroundColor: (baseStyle.color ?? colorScheme.onSurface)
                    .withValues(alpha: 0.14),
              ),
            ),
          );
          i = close + runLen;
          continue;
        }
        plainBuffer.write(source.substring(i, i + runLen));
        i += runLen;
        continue;
      }

      if (ch == 0x5F) {
        final runLen = _countRun(source, i, end, 0x5F, mathByStart);
        if (runLen >= 3) {
          final answer = cursor.takeNext();
          if (answer != null) {
            flushPlain();
            out.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.45),
                    ),
                  ),
                  child: MathText(
                    answer,
                    allowBlockScroll: false,
                    style: baseStyle.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          } else {
            plainBuffer.write(source.substring(i, i + runLen));
          }
          i += runLen;
          continue;
        }

        if (runLen == 2 &&
            (i == start || !_isWordChar(source.codeUnitAt(i - 1))) &&
            i + 2 < end &&
            !_isWhitespace(source.codeUnitAt(i + 2))) {
          final close = _findClosingDoubleUnderscore(
            source,
            from: i + 2,
            end: end,
            mathByStart: mathByStart,
          );
          if (close != -1) {
            flushPlain();
            _parseInlineRange(
              source: source,
              start: i + 2,
              end: close,
              mathByStart: mathByStart,
              baseStyle: baseStyle,
              colorScheme: colorScheme,
              cursor: cursor,
              isBold: true,
              isItalic: isItalic,
              out: out,
            );
            i = close + 2;
            continue;
          }
        }

        plainBuffer.write(source.substring(i, i + runLen));
        i += runLen;
        continue;
      }

      if (ch == 0x2A) {
        final runLen = _countRun(source, i, end, 0x2A, mathByStart);
        if (runLen >= 2 &&
            i + 2 < end &&
            !_isWhitespace(source.codeUnitAt(i + 2))) {
          final close = _findClosingStars(
            source,
            from: i + 2,
            end: end,
            count: 2,
            mathByStart: mathByStart,
          );
          if (close != -1) {
            flushPlain();
            _parseInlineRange(
              source: source,
              start: i + 2,
              end: close,
              mathByStart: mathByStart,
              baseStyle: baseStyle,
              colorScheme: colorScheme,
              cursor: cursor,
              isBold: true,
              isItalic: isItalic,
              out: out,
            );
            i = close + 2;
            continue;
          }
          plainBuffer.write('**');
          i += 2;
          continue;
        }

        if (runLen == 1 &&
            i + 1 < end &&
            !_isWhitespace(source.codeUnitAt(i + 1))) {
          final close = _findClosingStars(
            source,
            from: i + 1,
            end: end,
            count: 1,
            mathByStart: mathByStart,
          );
          if (close != -1) {
            flushPlain();
            _parseInlineRange(
              source: source,
              start: i + 1,
              end: close,
              mathByStart: mathByStart,
              baseStyle: baseStyle,
              colorScheme: colorScheme,
              cursor: cursor,
              isBold: isBold,
              isItalic: true,
              out: out,
            );
            i = close + 1;
            continue;
          }
        }

        plainBuffer.write('*');
        i += 1;
        continue;
      }

      plainBuffer.writeCharCode(ch);
      i++;
    }

    flushPlain();
  }

  static bool _isTableSeparatorLine(String line) =>
      _tableSeparatorPattern.hasMatch(line) ||
      _singleColumnSeparatorPattern.hasMatch(line);

  static List<_PromptBlock> _parseBlocks(String raw) {
    final lines = raw.split(RegExp(r'\r?\n'));
    final blocks = <_PromptBlock>[];
    final textBuffer = <String>[];

    void flushText() {
      while (textBuffer.isNotEmpty && textBuffer.first.trim().isEmpty) {
        textBuffer.removeAt(0);
      }
      while (textBuffer.isNotEmpty && textBuffer.last.trim().isEmpty) {
        textBuffer.removeLast();
      }
      if (textBuffer.isNotEmpty) {
        blocks.add(_PromptTextBlock(textBuffer.join('\n')));
        textBuffer.clear();
      }
    }

    var i = 0;
    while (i < lines.length) {
      if (i + 1 < lines.length &&
          lines[i].contains('|') &&
          _isTableSeparatorLine(lines[i + 1])) {
        final tableLines = <String>[lines[i], lines[i + 1]];
        var j = i + 2;
        while (j < lines.length &&
            lines[j].trim().isNotEmpty &&
            lines[j].contains('|')) {
          tableLines.add(lines[j]);
          j++;
        }

        final parsedRows = _parseTableLines(tableLines);
        if (parsedRows != null && parsedRows.isNotEmpty) {
          flushText();
          blocks.add(_PromptTableBlock(parsedRows));
          i = j;
          continue;
        }
      }

      textBuffer.add(lines[i]);
      i++;
    }

    flushText();
    return blocks;
  }

  static List<List<_PromptTableCell>>? _parseTableLines(
    List<String> tableLines,
  ) {
    final document = md.Document(
      extensionSet: md.ExtensionSet.none,
      blockSyntaxes: const [md.TableSyntax()],
      withDefaultBlockSyntaxes: true,
      withDefaultInlineSyntaxes: false,
      encodeHtml: false,
    );
    final nodes = document.parseLines(tableLines);
    final tableElement = nodes.whereType<md.Element>().firstWhere(
      (e) => e.tag == 'table',
      orElse: () => md.Element.empty('none'),
    );
    if (tableElement.tag != 'table') return null;

    final rows = <List<_PromptTableCell>>[];

    void addRow(md.Element rowElement, {required bool isHeader}) {
      final cells = <_PromptTableCell>[
        for (final cell in rowElement.children ?? const <md.Node>[])
          if (cell is md.Element && (cell.tag == 'th' || cell.tag == 'td'))
            _PromptTableCell(
              text: _unescapeTablePipesOutsideMath(cell.textContent.trim()),
              align: _alignmentFromCell(cell),
              isHeader: isHeader || cell.tag == 'th',
            ),
      ];
      if (cells.isNotEmpty) rows.add(cells);
    }

    for (final child in tableElement.children ?? const <md.Node>[]) {
      if (child is! md.Element) continue;
      if (child.tag == 'thead' || child.tag == 'tbody') {
        final isHeader = child.tag == 'thead';
        for (final row in child.children ?? const <md.Node>[]) {
          if (row is md.Element && row.tag == 'tr') {
            addRow(row, isHeader: isHeader);
          }
        }
      } else if (child.tag == 'tr') {
        addRow(child, isHeader: false);
      }
    }

    return rows;
  }

  static String _unescapeTablePipesOutsideMath(String input) {
    if (!input.contains(r'\|')) return input;
    final buffer = StringBuffer();
    var lastEnd = 0;

    for (final match in MathText.mathPattern.allMatches(input)) {
      if (match.start > lastEnd) {
        buffer.write(
          input.substring(lastEnd, match.start).replaceAll(r'\|', '|'),
        );
      }
      buffer.write(match.group(0));
      lastEnd = match.end;
    }

    if (lastEnd < input.length) {
      buffer.write(input.substring(lastEnd).replaceAll(r'\|', '|'));
    }
    return buffer.toString();
  }

  static TextAlign _alignmentFromCell(md.Element cell) {
    final style = cell.attributes['style'] ?? '';
    final align = cell.attributes['align'] ?? '';
    if (style.contains('center') || align == 'center') {
      return TextAlign.center;
    }
    if (style.contains('right') || align == 'right') {
      return TextAlign.end;
    }
    return TextAlign.start;
  }
}

sealed class _PromptBlock {
  const _PromptBlock();
}

final class _PromptTextBlock extends _PromptBlock {
  const _PromptTextBlock(this.value);
  final String value;
}

final class _PromptTableBlock extends _PromptBlock {
  const _PromptTableBlock(this.rows);
  final List<List<_PromptTableCell>> rows;
}

final class _PromptTableCell {
  const _PromptTableCell({
    required this.text,
    required this.align,
    required this.isHeader,
  });

  final String text;
  final TextAlign align;
  final bool isHeader;
}

final class _BlankCursor {
  _BlankCursor(this._answers);

  final List<String>? _answers;
  int _index = 0;

  bool get hasRemaining => _answers != null && _index < _answers.length;

  String? takeNext() {
    final list = _answers;
    if (list == null || _index >= list.length) return null;
    return list[_index++];
  }
}
