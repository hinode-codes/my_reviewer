import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';

import 'streaming_cursor.dart';

/// Where the streaming cursor can be drawn for a given piece of markdown.
enum StreamingCursorPlacement {
  /// Right after the last character, inside the last text block.
  inline,

  /// Under the content. Used when the text ends inside a fenced code block,
  /// where inline syntaxes do not run and the marker would show as a glyph.
  below,
}

/// Puts the cursor inside the rendered markdown instead of under it.
///
/// A marker character is appended to the text, an inline syntax turns it into
/// an element, and a builder renders that element as the blinking cursor, so
/// it sits in the text flow right after the last character.
abstract final class StreamingCursorMarkdown {
  static const String tag = 'streamingCursor';

  /// Private-use code point. The model never emits it, and it is never drawn
  /// because the syntax replaces it before rendering.
  static const String marker = '\uE000';

  static const String _backtickFence = '```';
  static const String _tildeFence = '~~~';

  static final List<md.InlineSyntax> inlineSyntaxes = [
    _StreamingCursorSyntax(),
  ];

  static final Map<String, MarkdownElementBuilder> builders = {
    tag: _StreamingCursorBuilder(),
  };

  static StreamingCursorPlacement placementFor(String text) {
    // A fence line toggles "inside a fence". Mixing ``` and ~~~ fences in one
    // transcription would fool this, which model output does not do.
    var insideFence = false;

    for (final line in text.split('\n')) {
      final trimmed = line.trimLeft();

      if (trimmed.startsWith(_backtickFence) ||
          trimmed.startsWith(_tildeFence)) {
        insideFence = !insideFence;
      }
    }

    return insideFence
        ? StreamingCursorPlacement.below
        : StreamingCursorPlacement.inline;
  }

  static String withMarker(String text) => '$text$marker';
}

class _StreamingCursorSyntax extends md.InlineSyntax {
  _StreamingCursorSyntax() : super(StreamingCursorMarkdown.marker);

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Element.empty(StreamingCursorMarkdown.tag));

    return true;
  }
}

class _StreamingCursorBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    // Match the surrounding text, so the cursor is as tall as a heading
    // when the text ends in one.
    return StreamingCursor(
      height:
          preferredStyle?.fontSize ??
          TranscriptionUiConstants.streamingCursorFallbackHeight,
    );
  }
}
