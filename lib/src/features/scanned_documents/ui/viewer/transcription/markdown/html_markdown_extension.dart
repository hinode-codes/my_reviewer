import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/transcription_markdown_extension.dart';

/// Adds support for common inline HTML tags emitted in Markdown / OCR output
/// (such as `<br>`, `<br/>`, `<u>`, `<mark>`, `<sub>`, `<sup>`, `<b>`, `<i>`,
/// `<s>`, `<del>`, `<ins>`, and `<code>`) to [TranscriptionMarkdownBody].
///
/// Why this is needed:
/// `md.ExtensionSet.gitHubWeb` parses inline HTML into raw `md.Element` nodes,
/// but `flutter_markdown_plus` ignores `<br>` and does not pair opening/closing
/// inline HTML tags (`<u>...</u>`, `<sub>...</sub>`, etc.).
class HtmlMarkdownExtension extends TranscriptionMarkdownExtension {
  const HtmlMarkdownExtension();

  static const String _underlineTag = 'u';
  static const String _markTag = 'mark';
  static const String _subTag = 'sub';
  static const String _supTag = 'sup';

  @override
  List<md.InlineSyntax> get inlineSyntaxes => [
    _HtmlBreakSyntax(),
    _InlineHtmlPairSyntax(),
  ];

  @override
  Map<String, MarkdownElementBuilder> get builders => {
    _underlineTag: _StyledHtmlInlineBuilder(_InlineHtmlStyle.underline),
    _markTag: _StyledHtmlInlineBuilder(_InlineHtmlStyle.mark),
    _subTag: _ScriptHtmlInlineBuilder(isSuperscript: false),
    _supTag: _ScriptHtmlInlineBuilder(isSuperscript: true),
  };
}

/// Converts `<br>`, `<br/>`, and `<br />` into real `md.Text('\n')` nodes.
///
/// Using an inline syntax instead of replacing `<br>` with `\n` beforehand
/// keeps multi-line Markdown table cells (`| line 1<br>line 2 | col 2 |`) on a
/// single source line so `TableSyntax` does not split the row, while still
/// rendering a true line break with proper `SelectionArea` copy behavior.
class _HtmlBreakSyntax extends md.InlineSyntax {
  _HtmlBreakSyntax() : super(r'<br\s*/?>', caseSensitive: false);

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    parser.addNode(md.Text('\n'));
    return true;
  }
}

/// Pairs inline HTML tags (`<u>...</u>`, `<mark>...</mark>`, `<sub>...</sub>`,
/// `<sup>...</sup>`, `<b>...</b>`, `<i>...</i>`, `<s>...</s>`, etc.) and parses
/// their inner Markdown content so nested formatting and `[illegible]` tokens
/// continue to work inside HTML wrappers.
class _InlineHtmlPairSyntax extends md.InlineSyntax {
  _InlineHtmlPairSyntax()
    : super(
        r'<(u|ins|mark|sub|sup|b|strong|i|em|s|del|code)\b[^>]*>([\s\S]*?)</\1\s*>',
        caseSensitive: false,
      );

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final rawTag = match.group(1)!.toLowerCase();
    final inner = match.group(2)!;
    final normalizedTag = switch (rawTag) {
      'ins' => 'u',
      'b' => 'strong',
      'i' => 'em',
      's' => 'del',
      _ => rawTag,
    };

    final children = md.InlineParser(inner, parser.document).parse();
    parser.addNode(md.Element(normalizedTag, children));
    return true;
  }
}

enum _InlineHtmlStyle { underline, mark }

class _StyledHtmlInlineBuilder extends MarkdownElementBuilder {
  _StyledHtmlInlineBuilder(this.kind);

  final _InlineHtmlStyle kind;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final text = element.textContent;
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final baseStyle =
        preferredStyle ?? parentStyle ?? theme.textTheme.bodyLarge;

    final styled = switch (kind) {
      _InlineHtmlStyle.underline => baseStyle?.copyWith(
        decoration: TextDecoration.underline,
      ),
      _InlineHtmlStyle.mark => baseStyle?.copyWith(
        backgroundColor: theme.colorScheme.tertiaryContainer.withValues(
          alpha: 0.65,
        ),
        color: theme.colorScheme.onTertiaryContainer,
      ),
    };

    return Text(text, style: styled);
  }
}

class _ScriptHtmlInlineBuilder extends MarkdownElementBuilder {
  _ScriptHtmlInlineBuilder({required this.isSuperscript});

  final bool isSuperscript;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final text = element.textContent;
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    final baseStyle =
        preferredStyle ?? parentStyle ?? Theme.of(context).textTheme.bodyLarge;
    final fontSize = (baseStyle?.fontSize ?? 16) * 0.75;
    final offsetY = isSuperscript ? -fontSize * 0.45 : fontSize * 0.25;

    return Transform.translate(
      offset: Offset(0, offsetY),
      child: Text(
        text,
        style: baseStyle?.copyWith(fontSize: fontSize, height: 1.0),
      ),
    );
  }
}
