class OptionTextSegment {
  const OptionTextSegment.text(this.raw) : isMath = false;
  const OptionTextSegment.math(this.raw) : isMath = true;

  final String raw;
  final bool isMath;
}

typedef DelimitedLatex = ({String open, String inner, String close});

/// Tokenizes inline/block LaTeX spans and performs semantic deletion so
/// Backspace removes one visible atom (digit, letter, symbol, or `\command`)
/// without leaving broken delimiters or empty wrappers.
abstract final class LatexInlineHelper {
  // Add regex field:
  static final RegExp _trailingSpaceCmdRegex = RegExp(r'\\[,;:!]\s*$');

  static final RegExp _leftRightCmdRegex = RegExp(
    r'\\(?:left|right)(?:\\[{}|.]|[()\[\]|.])$',
  );
  static final RegExp _wordCmdRegex = RegExp(r'\\[a-zA-Z]+$');
  static final RegExp _optionalHeaderRegex = RegExp(r'\\[a-zA-Z]+\[[^\]]*\]$');
  static final RegExp _emptyCommandRegex = RegExp(
    r'\\[a-zA-Z]+(?:\[\s*\])?(?:\{\s*\})+(?!\s*\{)',
  );
  static final RegExp _emptyScriptGroupRegex = RegExp(r'[\^_]\s*\{\s*\}');
  static final RegExp _danglingScriptRegex = RegExp(r'[\^_]\s*(?=\}|$)');

  static bool _isEscaped(String s, int index) {
    var backslashes = 0;
    for (var i = index - 1; i >= 0 && s.codeUnitAt(i) == 0x5C; i--) {
      backslashes++;
    }
    return backslashes.isOdd;
  }

  static bool _isWhitespace(int ch) =>
      ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x0D;

  static bool _isLowSurrogate(int ch) => ch >= 0xDC00 && ch <= 0xDFFF;
  static bool _isHighSurrogate(int ch) => ch >= 0xD800 && ch <= 0xDBFF;

  static int _previousCodePointStart(String s, int end) {
    if (end <= 0) return 0;
    if (end >= 2 &&
        _isLowSurrogate(s.codeUnitAt(end - 1)) &&
        _isHighSurrogate(s.codeUnitAt(end - 2))) {
      return end - 2;
    }
    return end - 1;
  }

  static String removeLastCodePoint(String s) {
    if (s.isEmpty) return '';
    return s.substring(0, _previousCodePointStart(s, s.length));
  }

  static int _findClosing(String s, int from, String delim) {
    var idx = from;
    while (idx <= s.length - delim.length) {
      final found = s.indexOf(delim, idx);
      if (found == -1) return -1;
      if (!_isEscaped(s, found)) return found;
      idx = found + 1;
    }
    return -1;
  }

  static List<OptionTextSegment> tokenize(String input) {
    if (input.isEmpty) return const [];

    final segments = <OptionTextSegment>[];
    var i = 0;
    var textStart = 0;

    void flushText(int end) {
      if (end > textStart) {
        segments.add(OptionTextSegment.text(input.substring(textStart, end)));
      }
    }

    while (i < input.length) {
      if (!_isEscaped(input, i)) {
        final pair = _matchOpeningDelimiter(input, i);
        if (pair != null) {
          final close = _findClosing(input, i + pair.open.length, pair.close);
          final contentStart = i + pair.open.length;
          if (close != -1 &&
              input.substring(contentStart, close).trim().isNotEmpty) {
            flushText(i);
            final end = close + pair.close.length;
            segments.add(OptionTextSegment.math(input.substring(i, end)));
            i = end;
            textStart = end;
            continue;
          }
          // Skip past an unclosed `$$` so the second `$` isn't treated as an
          // inline opener while typing display math.
          if (pair.open == r'$$') {
            i += 2;
            continue;
          }
        }
      }
      i++;
    }

    flushText(input.length);
    return segments;
  }

  static ({String open, String close})? _matchOpeningDelimiter(
    String input,
    int index,
  ) {
    if (input.startsWith(r'$$', index)) return (open: r'$$', close: r'$$');
    if (input.startsWith(r'\[', index)) return (open: r'\[', close: r'\]');
    if (input.startsWith(r'\(', index)) return (open: r'\(', close: r'\)');
    if (input.codeUnitAt(index) == 0x24) return (open: r'$', close: r'$');
    return null;
  }

  static DelimitedLatex? splitDelimiters(String raw) {
    if (raw.length >= 4 && raw.startsWith(r'$$') && raw.endsWith(r'$$')) {
      return (
        open: r'$$',
        inner: raw.substring(2, raw.length - 2),
        close: r'$$',
      );
    }
    if (raw.length >= 4 && raw.startsWith(r'\[') && raw.endsWith(r'\]')) {
      return (
        open: r'\[',
        inner: raw.substring(2, raw.length - 2),
        close: r'\]',
      );
    }
    if (raw.length >= 4 && raw.startsWith(r'\(') && raw.endsWith(r'\)')) {
      return (
        open: r'\(',
        inner: raw.substring(2, raw.length - 2),
        close: r'\)',
      );
    }
    if (raw.length >= 2 && raw.startsWith(r'$') && raw.endsWith(r'$')) {
      return (open: r'$', inner: raw.substring(1, raw.length - 1), close: r'$');
    }
    return null;
  }

  static String? deleteLastAtom(String rawToken) {
    final delim = splitDelimiters(rawToken);
    if (delim == null) {
      final shortened = removeLastCodePoint(rawToken);
      return shortened.isEmpty ? null : shortened;
    }

    var inner = _trimTrailingWhitespace(delim.inner);
    if (inner.isEmpty) return null;

    inner = _removeLastVisibleAtom(inner);
    inner = _cleanupEmptyWrappers(inner);
    inner = _trimTrailingWhitespace(inner);

    if (!_hasVisibleContent(inner)) return null;
    return '${delim.open}$inner${delim.close}';
  }

  static String _trimTrailingWhitespace(String s) {
    var end = s.length;
    while (end > 0 &&
        _isWhitespace(s.codeUnitAt(end - 1)) &&
        !_isEscaped(s, end - 1)) {
      end--;
    }
    return end == s.length ? s : s.substring(0, end);
  }

  static String _removeLastVisibleAtom(String inner) {
    var end = inner.length;

    while (end > 0) {
      final ch = inner.codeUnitAt(end - 1);
      final isBrace = ch == 0x7B || ch == 0x7D;
      if ((isBrace || _isWhitespace(ch)) && !_isEscaped(inner, end - 1)) {
        end--;
        continue;
      }
      if (ch == 0x5D &&
          !_isEscaped(inner, end - 1) &&
          inner.substring(end).contains('{')) {
        final prefix = inner.substring(0, end);
        final headerMatch = _optionalHeaderRegex.firstMatch(prefix);
        if (headerMatch != null && !_isEscaped(prefix, headerMatch.start)) {
          end--;
          continue;
        }
      }
      break;
    }

    if (end == 0) return '';

    final head = inner.substring(0, end);
    final suffix = inner.substring(end);
    final lrMatch = _leftRightCmdRegex.firstMatch(head);
    final cmdMatch = lrMatch == null ? _wordCmdRegex.firstMatch(head) : null;

    final int start;
    if (lrMatch != null && !_isEscaped(head, lrMatch.start)) {
      start = lrMatch.start;
    } else if (cmdMatch != null && !_isEscaped(head, cmdMatch.start)) {
      start = cmdMatch.start;
    } else if (head.length >= 2 &&
        _isEscaped(head, head.length - 1) &&
        !_isLowSurrogate(head.codeUnitAt(head.length - 1))) {
      start = head.length - 2;
    } else {
      start = _previousCodePointStart(head, head.length);
    }

    return head.substring(0, start) + suffix;
  }

  static String _cleanupEmptyWrappers(String input) {
    var current = input;
    for (var pass = 0; pass < 8; pass++) {
      var next = _removeUnescapedMatches(current, _emptyCommandRegex);
      next = _removeUnescapedMatches(next, _emptyScriptGroupRegex);
      next = _removeUnescapedMatches(next, _danglingScriptRegex);
      // Inside _cleanupEmptyWrappers, after _danglingScriptRegex:
      next = _removeUnescapedMatches(next, _trailingSpaceCmdRegex);
      if (next == current) break;
      current = next;
    }
    return current;
  }

  static String _removeUnescapedMatches(String s, RegExp pattern) {
    final matches = pattern.allMatches(s).toList();
    if (matches.isEmpty) return s;

    var out = s;
    for (var i = matches.length - 1; i >= 0; i--) {
      final m = matches[i];
      if (!_isEscaped(out, m.start)) {
        out = out.substring(0, m.start) + out.substring(m.end);
      }
    }
    return out;
  }

  static bool _hasVisibleContent(String inner) {
    for (var i = 0; i < inner.length; i++) {
      final ch = inner.codeUnitAt(i);
      if (_isWhitespace(ch) && !_isEscaped(inner, i)) continue;
      if ((ch == 0x7B || ch == 0x7D) && !_isEscaped(inner, i)) continue;
      return true;
    }
    return false;
  }
}
