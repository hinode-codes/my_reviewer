import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';

enum LetteredMarker { lowerAlpha, upperAlpha, lowerRoman, upperRoman }

// `- a. Text` (what normalizeArrowBullets emits).
final RegExp _letteredItemRegex = RegExp(
  r'^([ \t]*)[-*+][ \t]+([a-zA-Z]|[ivxIVX]+)\.[ \t]+(\S.*)$',
);
final RegExp _romanOnlyRegex = RegExp(r'^[ivxIVX]+$');

/// Render-time only. Lettered items become ordered-list items whose number is
/// a sentinel ([_sentinelBase] + kind + ordinal); [bulletBuilder] decodes it
/// back into `a.`, `B.`, `iv.`... Stored Markdown is never changed.
abstract final class LetteredListMarkdown {
  // 9 digits is the most CommonMark allows; real numbered lists never get here.
  static const int _sentinelBase = 900000000;
  static const int _kindStride = 1000;
  static const int _lowerA = 0x61;
  static const int _alphabetSize = 26;
  static const String _unorderedBullet = '•';
  static const List<(int, String)> _romanNumerals = [
    (1000, 'M'),
    (900, 'CM'),
    (500, 'D'),
    (400, 'CD'),
    (100, 'C'),
    (90, 'XC'),
    (50, 'L'),
    (40, 'XL'),
    (10, 'X'),
    (9, 'IX'),
    (5, 'V'),
    (4, 'IV'),
    (1, 'I'),
  ];

  /// Rewrites lettered list items (outside fenced code) for rendering.
  static String prepare(String markdown) {
    final lines = markdown.split('\n');
    var inFence = false;
    var changed = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];

      if (line.trimLeft().startsWith('```')) {
        inFence = !inFence;
        continue;
      }

      if (inFence) {
        continue;
      }

      final match = _letteredItemRegex.firstMatch(line);

      if (match == null) {
        continue;
      }

      final number = _sentinelNumber(match.group(2)!);

      if (number == null) {
        continue;
      }

      // Only the first item's number matters to the parser (it becomes the
      // list's start); each item carries its own label so a list that
      // continues from `d.` still starts at d.
      lines[i] = '${match.group(1)}$number. ${match.group(3)}';
      changed = true;
    }

    return changed ? lines.join('\n') : markdown;
  }

  /// Pass to `MarkdownBody.bulletBuilder`. Replaces every bullet in the body,
  /// so it also draws the normal `•` and `1.` markers.
  static Widget bulletBuilder(MarkdownBulletParameters parameters) {
    return Builder(
      builder: (context) {
        final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
          height: TranscriptionUiConstants.transcriptionLineHeight,
        );
        final (label, alignment) = switch (parameters.style) {
          BulletStyle.unorderedList => (_unorderedBullet, Alignment.center),
          BulletStyle.orderedList => (
            _orderedLabel(parameters.index + 1),
            Alignment.centerRight,
          ),
        };

        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignment,
          child: Text(label, style: style),
        );
      },
    );
  }

  static String _orderedLabel(int number) {
    if (number < _sentinelBase) {
      return '$number.';
    }

    final relative = number - _sentinelBase;
    final kindCode = relative ~/ _kindStride;
    final ordinal = relative % _kindStride;

    if (kindCode < 1 || kindCode > LetteredMarker.values.length) {
      return '$number.';
    }

    final label = switch (LetteredMarker.values[kindCode - 1]) {
      LetteredMarker.lowerAlpha => _alphaLabel(ordinal),
      LetteredMarker.upperAlpha => _alphaLabel(ordinal).toUpperCase(),
      LetteredMarker.lowerRoman => _romanLabel(ordinal).toLowerCase(),
      LetteredMarker.upperRoman => _romanLabel(ordinal),
    };

    return '$label.';
  }

  static int? _sentinelNumber(String label) {
    final marker = _markerOf(label);
    final ordinal = switch (marker) {
      LetteredMarker.lowerAlpha || LetteredMarker.upperAlpha =>
        label.toLowerCase().codeUnitAt(0) - (_lowerA - 1),
      LetteredMarker.lowerRoman ||
      LetteredMarker.upperRoman => _romanValue(label),
    };

    if (ordinal < 1 || ordinal >= _kindStride) {
      return null;
    }

    return _sentinelBase + (marker.index + 1) * _kindStride + ordinal;
  }

  // `i`/`I` and multi-letter numerals are roman; any other single letter is
  // alphabetic (so `v.` and `x.` are letters).
  static LetteredMarker _markerOf(String label) {
    final isRoman =
        _romanOnlyRegex.hasMatch(label) &&
        (label.length > 1 || label == 'i' || label == 'I');
    final isLower = label == label.toLowerCase();

    if (isRoman) {
      return isLower ? LetteredMarker.lowerRoman : LetteredMarker.upperRoman;
    }

    return isLower ? LetteredMarker.lowerAlpha : LetteredMarker.upperAlpha;
  }

  static String _alphaLabel(int ordinal) {
    var remaining = ordinal;
    var label = '';

    while (remaining > 0) {
      remaining -= 1;
      label = String.fromCharCode(_lowerA + remaining % _alphabetSize) + label;
      remaining ~/= _alphabetSize;
    }

    return label;
  }

  static String _romanLabel(int ordinal) {
    var remaining = ordinal;
    final buffer = StringBuffer();

    for (final (value, numeral) in _romanNumerals) {
      while (remaining >= value) {
        buffer.write(numeral);
        remaining -= value;
      }
    }

    return buffer.toString();
  }

  static int _romanValue(String label) {
    var total = 0;

    for (var i = 0; i < label.length; i++) {
      final current = _romanDigit(label[i]);
      final next = i + 1 < label.length ? _romanDigit(label[i + 1]) : 0;
      total += current < next ? -current : current;
    }

    return total;
  }

  static int _romanDigit(String char) {
    return switch (char.toLowerCase()) {
      'i' => 1,
      'v' => 5,
      'x' => 10,
      _ => 0,
    };
  }
}
