import 'dart:math' as math;

final RegExp _fencedCodeBlockRegex = RegExp(r'```[\s\S]*?(?:```|$)');
final RegExp _illegibleRegex = RegExp(r'\[illegible\]', caseSensitive: false);
final RegExp _whitespaceRunRegex = RegExp(r'\s+');

typedef IllegibleOccurrence = ({int start, int end, String text});

abstract final class IllegibleText {
  static const String token = '[illegible]';
  static const String numberedPattern = r'\[illegible:(\d+)\]';

  /// Every `[illegible]` outside fenced code, in document order.
  static Iterable<IllegibleOccurrence> occurrences(String markdown) sync* {
    var cursor = 0;

    for (final fence in _fencedCodeBlockRegex.allMatches(markdown)) {
      yield* _inProse(markdown, cursor, fence.start);
      cursor = fence.end;
    }

    yield* _inProse(markdown, cursor, markdown.length);
  }

  static Iterable<IllegibleOccurrence> _inProse(
    String markdown,
    int from,
    int to,
  ) sync* {
    for (final match in _illegibleRegex.allMatches(
      markdown.substring(from, to),
    )) {
      yield (
        start: from + match.start,
        end: from + match.end,
        text: match.group(0)!,
      );
    }
  }

  /// Render-time: `[illegible]` -> `[illegible:N]` so the syntax knows which
  /// occurrence a tap belongs to. Never store this form.
  static String numbered(String markdown) {
    return _splice(markdown, (index, _) => '[illegible:$index]');
  }

  /// Replaces the [index]th occurrence. Returns [markdown] unchanged if the
  /// replacement is blank or the index is out of range.
  static String replaceAt(String markdown, int index, String replacement) {
    final cleaned = replacement.replaceAll(_whitespaceRunRegex, ' ').trim();

    if (cleaned.isEmpty) {
      return markdown;
    }

    return _splice(markdown, (i, original) => i == index ? cleaned : original);
  }

  /// Text on the same line before/after the [index]th occurrence.
  static ({String before, String after})? contextAround(
    String markdown,
    int index, {
    int radius = 60,
  }) {
    final occurrence = occurrences(markdown).elementAtOrNull(index);

    if (occurrence == null) {
      return null;
    }

    final lineStart = occurrence.start == 0
        ? 0
        : markdown.lastIndexOf('\n', occurrence.start - 1) + 1;
    final nextBreak = markdown.indexOf('\n', occurrence.end);
    final lineEnd = nextBreak == -1 ? markdown.length : nextBreak;

    return (
      before: markdown.substring(
        math.max(lineStart, occurrence.start - radius),
        occurrence.start,
      ),
      after: markdown.substring(
        occurrence.end,
        math.min(lineEnd, occurrence.end + radius),
      ),
    );
  }

  static String _splice(
    String markdown,
    String Function(int index, String original) replacementFor,
  ) {
    final buffer = StringBuffer();
    var cursor = 0;
    var index = 0;

    for (final occurrence in occurrences(markdown)) {
      buffer
        ..write(markdown.substring(cursor, occurrence.start))
        ..write(replacementFor(index, occurrence.text));
      cursor = occurrence.end;
      index++;
    }

    buffer.write(markdown.substring(cursor));

    return buffer.toString();
  }
}
