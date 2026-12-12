import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_highlight.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_text.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/transcription_markdown_extension.dart';

typedef IllegibleTapCallback = void Function(BuildContext context, int index);

/// Numbers `[illegible]` occurrences at render time and renders them as
/// highlighted inline tokens—optionally tappable via [onTap].
class IllegibleMarkdownExtension extends TranscriptionMarkdownExtension {
  const IllegibleMarkdownExtension({this.onTap});

  static const String _tag = 'illegible';
  static const String _indexAttribute = 'index';

  final IllegibleTapCallback? onTap;

  @override
  String transformData(String data) => IllegibleText.numbered(data);

  @override
  List<md.InlineSyntax> get inlineSyntaxes => [_IllegibleSyntax()];

  @override
  Map<String, MarkdownElementBuilder> get builders => {
    _tag: _IllegibleBuilder(onTap),
  };
}

class _IllegibleSyntax extends md.InlineSyntax {
  _IllegibleSyntax() : super(IllegibleText.numberedPattern);

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final element = md.Element.text(
      IllegibleMarkdownExtension._tag,
      IllegibleText.token,
    )..attributes[IllegibleMarkdownExtension._indexAttribute] = match.group(1)!;

    parser.addNode(element);
    return true;
  }
}

class _IllegibleBuilder extends MarkdownElementBuilder {
  _IllegibleBuilder(this.onTap);

  final IllegibleTapCallback? onTap;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final index = int.tryParse(
      element.attributes[IllegibleMarkdownExtension._indexAttribute] ?? '',
    );

    if (index == null) {
      return null;
    }

    final callback = onTap;

    return IllegibleHighlight(
      label: IllegibleText.token,
      style: parentStyle ?? Theme.of(context).textTheme.bodyLarge,
      onTap: callback == null ? null : () => callback(context, index),
    );
  }
}
