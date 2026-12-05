const String ocrInstruction = 'Transcribe this handwritten page to Markdown.';

final RegExp _markdownFenceRegex = RegExp(
  r'^```(?:markdown|md)?[ \t]*\n([\s\S]*?)\n?```\s*$',
);
final RegExp _leadingOpenFenceRegex = RegExp(r'^```(?:markdown|md)?[ \t]*\n');
final RegExp _trailingCloseFenceRegex = RegExp(r'\n?```\s*$');
final RegExp _chatTemplateLeakRegex = RegExp(
  r'<\|(?:im_start|im_end|endoftext)\|>',
);
final RegExp _leadingWhitespaceRegex = RegExp(r'^\s+');
final RegExp _excessSpacesRegex = RegExp(r' {9,}');
final RegExp _excessNewlinesRegex = RegExp(r'\n{4,}');
final RegExp _fencedCodeBlockRegex = RegExp(r'```[\s\S]*?(?:```|$)');
final RegExp _listHeadRegex = RegExp(r'^([ \t]*)(\d+|[a-zA-Z])(\.[ \t]+.*)$');
final RegExp _arrowLineRegex = RegExp(r'^([ \t]*)>[ \t]+(.*)$');
final RegExp _alphaRomanListRegex = RegExp(
  r'^([ \t]*)((?:[a-zA-Z]|[ivxIVX]+)\.)[ \t]+(.*)$',
);
// Line-anchored twin of _alphaRomanListRegex, used only for the early-exit
// guard in normalizeArrowBullets. Without multiLine, `^` matches only at the
// start of the whole text, so "does any line look like `a.`?" is always false
// unless line 1 is one, and lettered sub-lists silently skip normalization
// (they then render as paragraph text inside the parent list item).
final RegExp _alphaRomanListAnyLineRegex = RegExp(
  r'^([ \t]*)((?:[a-zA-Z]|[ivxIVX]+)\.)[ \t]+(.*)$',
  multiLine: true,
);
final RegExp _standardListRegex = RegExp(r'^([ \t]*)((?:[-*+]|\d+\.)[ \t]+)');

// Degenerate Markdown patterns to catch during inference:
final RegExp _degenerateMdCharFloodRegex = RegExp(r'([-=*_#|`~])\1{19,}');
final RegExp _emptyListSpamRegex = RegExp(
  r'(?:^(?:[-*+]|\d+\.)[ \t]*$\n?){4,}',
  multiLine: true,
);
final RegExp _emptyHeadingSpamRegex = RegExp(
  r'(?:^#{1,6}[ \t]*$\n?){3,}',
  multiLine: true,
);
final RegExp _emptyTableRowSpamRegex = RegExp(
  r'(?:^\|(?:[ \t:-]*\|)+\s*$\n?){4,}',
  multiLine: true,
);
final RegExp _repeatedLinesRegex = RegExp(
  r'^(?!\s*$)(.+)$(?:\r?\n\1$){3,}',
  multiLine: true,
);

/// Strips accidental outer ```markdown ... ``` wrappers if the model emits them,
/// truncates leaked chat-template tokens, normalizes whitespace, repairs
/// mistyped sequential list markers, normalizes lists/arrow bullets, and
/// returns clean Markdown text.
String cleanOcrMarkdown(String text) {
  var cleaned = text.trim();

  if (cleaned.isEmpty) {
    return '';
  }

  final leakMatch = _chatTemplateLeakRegex.firstMatch(cleaned);

  if (leakMatch != null) {
    cleaned = cleaned.substring(0, leakMatch.start).trim();
  }

  final fullMatch = _markdownFenceRegex.firstMatch(cleaned);

  if (fullMatch != null) {
    cleaned = fullMatch.group(1)!.trim();
  } else if (_leadingOpenFenceRegex.hasMatch(cleaned)) {
    cleaned = cleaned
        .replaceFirst(_leadingOpenFenceRegex, '')
        .replaceFirst(_trailingCloseFenceRegex, '')
        .trim();
  }

  cleaned = clampMarkdownWhitespace(cleaned);
  cleaned = repairListMarkerTypos(cleaned);
  return normalizeArrowBullets(cleaned);
}

/// Clamps consecutive spaces to 8 (preserving Markdown indentation & 2-space
/// line breaks) and consecutive newlines to 3, and strips leading whitespace.
String clampMarkdownWhitespace(String text) {
  var result = text.replaceFirst(_leadingWhitespaceRegex, '');
  result = result.replaceAll(_excessSpacesRegex, '        ');
  result = result.replaceAll(_excessNewlinesRegex, '\n\n\n');

  return result;
}

/// Repairs OCR marker misreads sandwiched between sequential sibling list items
/// at the same indentation level:
/// - `4.`, `b.`, `6.` -> `4.`, `5.`, `6.`
/// - `a.`, `2.`, `c.` -> `a.`, `b.`, `c.`
String repairListMarkerTypos(String text) {
  final buffer = StringBuffer();
  var lastIndex = 0;

  for (final match in _fencedCodeBlockRegex.allMatches(text)) {
    buffer.write(
      _repairListMarkersInProse(text.substring(lastIndex, match.start)),
    );
    buffer.write(match.group(0));
    lastIndex = match.end;
  }
  buffer.write(_repairListMarkersInProse(text.substring(lastIndex)));

  return buffer.toString();
}

class _ListHead {
  _ListHead({
    required this.lineIndex,
    required this.indent,
    required this.rawMarker,
    required this.rest,
  });

  final int lineIndex;
  final int indent;
  String rawMarker;
  final String rest;

  int? get asInt => int.tryParse(rawMarker);

  int? get asAlphaCode {
    if (rawMarker.length != 1) return null;
    final code = rawMarker.codeUnitAt(0);
    if (code >= 65 && code <= 90) return code; // A-Z
    if (code >= 97 && code <= 122) return code; // a-z
    return null;
  }
}

String _repairListMarkersInProse(String prose) {
  final lines = prose.split('\n');
  final headsByIndent = <int, List<_ListHead>>{};

  for (var i = 0; i < lines.length; i++) {
    final m = _listHeadRegex.firstMatch(lines[i]);
    if (m == null) continue;

    final indent = m.group(1)!.replaceAll('\t', '  ').length;
    headsByIndent
        .putIfAbsent(indent, () => [])
        .add(
          _ListHead(
            lineIndex: i,
            indent: indent,
            rawMarker: m.group(2)!,
            rest: m.group(3)!,
          ),
        );
  }

  for (final siblings in headsByIndent.values) {
    for (var i = 1; i + 1 < siblings.length; i++) {
      final prev = siblings[i - 1];
      final curr = siblings[i];
      final next = siblings[i + 1];

      // Sandwiched between two sequential numbers (e.g., 4, b, 6 -> 5)
      final prevNum = prev.asInt;
      final nextNum = next.asInt;
      if (prevNum != null &&
          nextNum != null &&
          nextNum - prevNum == 2 &&
          curr.asInt != prevNum + 1) {
        curr.rawMarker = '${prevNum + 1}';
        lines[curr.lineIndex] =
            '${' ' * curr.indent}${curr.rawMarker}${curr.rest}';
        continue;
      }

      // Sandwiched between two sequential letters (e.g., a, 2, c -> b)
      final prevAlpha = prev.asAlphaCode;
      final nextAlpha = next.asAlphaCode;
      if (prevAlpha != null &&
          nextAlpha != null &&
          nextAlpha - prevAlpha == 2 &&
          curr.asAlphaCode != prevAlpha + 1) {
        curr.rawMarker = String.fromCharCode(prevAlpha + 1);
        lines[curr.lineIndex] =
            '${' ' * curr.indent}${curr.rawMarker}${curr.rest}';
      }
    }
  }

  return lines.join('\n');
}

/// Normalizes lettered/roman sub-lists (`a.`, `b.`, `i.`) and handwritten `>`
/// bullets into nested Markdown lists (`- a. ...`, `- \> ...`) while preserving
/// callout blockquotes (`> [!NOTE]`) and fenced code blocks.
String normalizeArrowBullets(String text) {
  if (!text.contains('>') && !_alphaRomanListAnyLineRegex.hasMatch(text)) {
    return text;
  }

  final buffer = StringBuffer();
  var lastIndex = 0;

  for (final match in _fencedCodeBlockRegex.allMatches(text)) {
    buffer.write(
      _normalizeListsInProse(text.substring(lastIndex, match.start)),
    );
    buffer.write(match.group(0));
    lastIndex = match.end;
  }
  buffer.write(_normalizeListsInProse(text.substring(lastIndex)));

  return buffer.toString();
}

String _normalizeListsInProse(String prose) {
  final lines = prose.split('\n');
  final out = <String>[];
  var i = 0;

  while (i < lines.length) {
    // 1. Convert `  a. Text` / `  b. Text` into real Markdown list items: `  - a. Text`
    final alphaMatch = _alphaRomanListRegex.firstMatch(lines[i]);
    if (alphaMatch != null) {
      final rawLeading = alphaMatch.group(1)!.replaceAll('\t', '  ');
      final indent = rawLeading.isEmpty ? '  ' : rawLeading;
      final label = alphaMatch.group(2)!;
      final content = alphaMatch.group(3)!;
      out.add('$indent- $label$content');
      i++;
      continue;
    }

    // 2. Convert contiguous `> ...` blocks into nested `- \> ...` items
    final firstArrow = _arrowLineRegex.firstMatch(lines[i]);
    if (firstArrow == null) {
      out.add(lines[i]);
      i++;
      continue;
    }

    final blockStart = i;
    final matches = <RegExpMatch>[];
    while (i < lines.length) {
      final m = _arrowLineRegex.firstMatch(lines[i]);
      if (m == null) break;
      matches.add(m);
      i++;
    }

    if (matches.first.group(2)!.startsWith('[!')) {
      for (var j = blockStart; j < i; j++) {
        out.add(lines[j]);
      }
      continue;
    }

    // Look back at already-emitted `out` lines so normalized `- a.` items are detected
    var prevIdx = out.length - 1;
    while (prevIdx >= 0 && out[prevIdx].trim().isEmpty) {
      prevIdx--;
    }
    while (prevIdx > 0 &&
        !_standardListRegex.hasMatch(out[prevIdx]) &&
        out[prevIdx].startsWith('  ')) {
      prevIdx--;
    }

    final parentLine = prevIdx >= 0 ? out[prevIdx] : '';
    final parentMatch = _standardListRegex.firstMatch(parentLine);

    final baseIndent = parentMatch != null
        ? ' ' * (parentMatch.group(1)!.length + parentMatch.group(2)!.length)
        : '';

    final rawIndents = matches
        .map((m) => m.group(1)!.replaceAll('\t', '  ').length)
        .toList();
    final minIndent = rawIndents.reduce((a, b) => a < b ? a : b);

    for (var k = 0; k < matches.length; k++) {
      final rel = rawIndents[k] - minIndent;
      final nest = rel == 0 ? 0 : ((rel + 1) ~/ 2);
      out.add('$baseIndent${'  ' * nest}- \\>${matches[k].group(2)!}');
    }
  }

  return out.join('\n');
}

/// Returns `true` when the rolling Markdown tail is stuck in a degenerate loop:
/// - 40+ spaces or 10+ newlines
/// - 20+ repeated Markdown symbols (`---`, `|||`, `###`, `***`, ```` ``` ````)
/// - 4+ empty bullet/numbered list items (`- \n- \n- \n- `)
/// - 3+ empty Markdown headings (`## \n## \n## `)
/// - 4+ empty Markdown table rows (`| | |\n| | |`)
/// - 4 consecutive identical non-empty lines
bool isRunawayMarkdown(String tail) {
  if (tail.contains(' ' * 40)) {
    return true;
  }

  if (tail.contains('\n' * 10)) {
    return true;
  }

  if (_degenerateMdCharFloodRegex.hasMatch(tail)) {
    return true;
  }

  if (_emptyListSpamRegex.hasMatch(tail)) {
    return true;
  }

  if (_emptyHeadingSpamRegex.hasMatch(tail)) {
    return true;
  }

  if (_emptyTableRowSpamRegex.hasMatch(tail)) {
    return true;
  }

  if (_repeatedLinesRegex.hasMatch(tail)) {
    return true;
  }

  return false;
}

/// Guards a live Markdown token stream with whitespace clamping, chat-marker
/// cutoff, and runaway Markdown loop termination.
Stream<String> guardOcrMarkdownStream(
  Stream<String> source, {
  String initialText = '',
  int windowSize = 400,
}) async* {
  final sanitizedInitial = clampMarkdownWhitespace(initialText);
  final rawTail = StringBuffer(
    sanitizedInitial.length > windowSize
        ? sanitizedInitial.substring(sanitizedInitial.length - windowSize)
        : sanitizedInitial,
  );

  var hasContent = sanitizedInitial.isNotEmpty;
  var trailingSpaces = _trailingCount(sanitizedInitial, ' ');
  var trailingNewlines = _trailingCount(sanitizedInitial, '\n');

  await for (final chunk in source) {
    if (chunk.isEmpty) {
      continue;
    }

    final leakMatch = _chatTemplateLeakRegex.firstMatch(chunk);
    final usable = leakMatch != null
        ? chunk.substring(0, leakMatch.start)
        : chunk;

    if (usable.isNotEmpty) {
      // Check runaway on the unclamped rolling tail so 40+ spaces or 10+
      // newlines still trigger even though emitted text is clamped to 8 / 3.
      rawTail.write(usable);
      var tail = rawTail.toString();
      if (tail.length > windowSize) {
        tail = tail.substring(tail.length - windowSize);
        rawTail
          ..clear()
          ..write(tail);
      }

      if (isRunawayMarkdown(tail)) {
        break;
      }

      final out = StringBuffer();
      for (var i = 0; i < usable.length; i++) {
        final ch = usable[i];

        if (!hasContent) {
          if (ch == ' ' || ch == '\n' || ch == '\r' || ch == '\t') {
            continue;
          }
          hasContent = true;
        }

        if (ch == ' ') {
          trailingNewlines = 0;
          if (trailingSpaces >= 8) continue;
          trailingSpaces++;
          out.write(ch);
        } else if (ch == '\n') {
          trailingSpaces = 0;
          if (trailingNewlines >= 3) continue;
          trailingNewlines++;
          out.write(ch);
        } else {
          trailingSpaces = 0;
          trailingNewlines = 0;
          out.write(ch);
        }
      }

      final delta = out.toString();
      if (delta.isNotEmpty) {
        yield delta;
      }
    }

    if (leakMatch != null) {
      break;
    }
  }
}

int _trailingCount(String text, String char) {
  var count = 0;
  for (var i = text.length - 1; i >= 0 && text[i] == char; i--) {
    count++;
  }
  return count;
}

final RegExp _whitespaceRegex = RegExp(r'\s');
final RegExp _wordSplitRegex = RegExp(r'\s+');

/// Trims any trailing incomplete word so LLM generation resumes cleanly on a
/// natural word boundary without subword artifacts.
String preparePrefill(String? rawPartial) {
  if (rawPartial == null || rawPartial.isEmpty) {
    return '';
  }

  final lastWhitespace = rawPartial.lastIndexOf(_whitespaceRegex);
  if (lastWhitespace <= 0) {
    return '';
  }

  return rawPartial.substring(0, lastWhitespace + 1);
}

/// Counts whitespace-delimited words in [text].
int countWords(String text) {
  if (text.isEmpty) {
    return 0;
  }

  return text.split(_wordSplitRegex).where((w) => w.isNotEmpty).length;
}

/// Estimates reading duration in milliseconds for [wordCount] at
/// [wordsPerMinute].
int estimateReadTimeMs(int wordCount, {int wordsPerMinute = 200}) {
  if (wordCount <= 0 || wordsPerMinute <= 0) {
    return 0;
  }

  return ((wordCount / wordsPerMinute) * 60 * 1000).round();
}

/// Strips an unclosed leading ```markdown fence during live streaming so
/// Markdown renderers display formatted text immediately instead of one giant
/// code block until the closing fence arrives.
String cleanStreamingOcrMarkdown(String rawBuffer) {
  var cleaned = rawBuffer.replaceFirst(_leadingWhitespaceRegex, '');
  if (cleaned.isEmpty) {
    return '';
  }

  final leakMatch = _chatTemplateLeakRegex.firstMatch(cleaned);
  if (leakMatch != null) {
    cleaned = cleaned.substring(0, leakMatch.start);
  }

  // Strip leading ```markdown / ```md / ``` fence even before closing fence arrives.
  cleaned = cleaned.replaceFirst(_leadingOpenFenceRegex, '');

  // If a closing fence has already arrived at the end, strip it too.
  cleaned = cleaned.replaceFirst(_trailingCloseFenceRegex, '');

  cleaned = clampMarkdownWhitespace(cleaned);
  cleaned = repairListMarkerTypos(cleaned);
  return normalizeArrowBullets(cleaned);
}
