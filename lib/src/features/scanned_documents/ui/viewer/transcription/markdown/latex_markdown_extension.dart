import 'dart:math' as math;

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/transcription_markdown_extension.dart';

/// Adds inline (`$...$`, `$$...$$`, `\(...\)`) and block (`$$...$$`, `\[...\]`)
/// LaTeX rendering to [TranscriptionMarkdownBody].
class LatexMarkdownExtension extends TranscriptionMarkdownExtension {
  const LatexMarkdownExtension();

  static const String blockTag = 'latexBlock';
  static const String inlineTag = 'latexInline';

  @override
  List<md.BlockSyntax> get blockSyntaxes => const [LatexBlockSyntax()];

  @override
  List<md.InlineSyntax> get inlineSyntaxes => [LatexInlineSyntax()];

  @override
  Map<String, MarkdownElementBuilder> get builders => {
    blockTag: _LatexElementBuilder(isBlock: true),
    inlineTag: _LatexElementBuilder(isBlock: false),
  };
}

class LatexBlockSyntax extends md.BlockSyntax {
  const LatexBlockSyntax();

  static final _singleLinePattern = RegExp(
    r'^\s*(?:\$\$(.+?)\$\$|\\\[(.+?)\\\])\s*$',
  );
  static final _openingPattern = RegExp(r'^\s*(\$\$|\\\[)\s*(.*)$');

  @override
  RegExp get pattern => _openingPattern;

  @override
  bool canParse(md.BlockParser parser) {
    return _openingPattern.hasMatch(parser.current.content);
  }

  @override
  md.Node? parse(md.BlockParser parser) {
    final firstLine = parser.current.content;

    final singleMatch = _singleLinePattern.firstMatch(firstLine);
    if (singleMatch != null) {
      final tex = (singleMatch.group(1) ?? singleMatch.group(2) ?? '').trim();
      parser.advance();
      return md.Element(LatexMarkdownExtension.blockTag, [md.Text(tex)]);
    }

    final openMatch = _openingPattern.firstMatch(firstLine)!;
    final delimiter = openMatch.group(1)!;
    final closeDelimiter = delimiter == r'$$' ? r'$$' : r'\]';
    final buffer = StringBuffer();

    final firstRemainder = openMatch.group(2)?.trim() ?? '';
    if (firstRemainder.isNotEmpty) {
      buffer.writeln(firstRemainder);
    }

    parser.advance();

    while (!parser.isDone) {
      final line = parser.current.content;
      final closeIndex = line.indexOf(closeDelimiter);
      if (closeIndex != -1) {
        final beforeClose = line.substring(0, closeIndex).trimRight();
        if (beforeClose.isNotEmpty) {
          buffer.writeln(beforeClose);
        }
        parser.advance();
        break;
      }
      buffer.writeln(line);
      parser.advance();
    }

    return md.Element(LatexMarkdownExtension.blockTag, [
      md.Text(buffer.toString().trim()),
    ]);
  }
}

class LatexInlineSyntax extends md.InlineSyntax {
  LatexInlineSyntax() : super(_pattern);

  // Matches:
  // 1. $$...$$ (inline double-dollar)
  // 2. \(...\) (LaTeX inline parens)
  // 3. $...$   (single-dollar math, avoiding currency like $50 or $10-$20)
  static const String _pattern =
      r'\$\$([^\n]+?)\$\$|\\\(([^\n]+?)\\\)|(?<!\\)\$(?!\s)((?:\\\$|[^$\n])*?(?<![\s\\]))\$(?!\d)';

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final tex = (match.group(1) ?? match.group(2) ?? match.group(3) ?? '')
        .trim();
    if (tex.isEmpty) {
      return false;
    }

    parser.addNode(md.Element.text(LatexMarkdownExtension.inlineTag, tex));
    return true;
  }
}

class _LatexElementBuilder extends MarkdownElementBuilder {
  _LatexElementBuilder({required this.isBlock});

  final bool isBlock;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final rawTex = element.textContent.trim();
    if (rawTex.isEmpty) {
      return const SizedBox.shrink();
    }

    final tex = isBlock ? _normalizeBlockMultiline(rawTex) : rawTex;
    final theme = Theme.of(context);
    final baseStyle =
        preferredStyle ??
        parentStyle ??
        theme.textTheme.bodyLarge?.copyWith(
          height: TranscriptionUiConstants.transcriptionLineHeight,
        );

    final mathWidget = Math.tex(
      tex,
      mathStyle: isBlock ? MathStyle.display : MathStyle.text,
      textStyle: baseStyle,
      onErrorFallback: (FlutterMathException _) {
        final delimiter = isBlock ? r'$$' : r'$';
        return Text(
          '$delimiter$rawTex$delimiter',
          style: baseStyle?.copyWith(
            fontFamily: 'monospace',
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
      },
    );

    if (isBlock) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: mathWidget,
          ),
        ),
      );
    }

    // Inline elements sit inside a WidgetSpan, which gives unbounded maxWidth.
    // Capping to the available content width lets BoxFit.scaleDown shrink
    // wide inline equations proportionally while still supporting intrinsic
    // layout inside Markdown tables.
    final media = MediaQuery.of(context);
    final maxInlineWidth = math.max(
      120.0,
      media.size.width -
          media.padding.horizontal -
          TranscriptionUiConstants.contentPadding.horizontal,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxInlineWidth),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: mathWidget,
      ),
    );
  }

  /// Wraps display equations containing top-level `\\` line breaks in a
  /// `gathered` environment so multi-line derivations stack vertically rather
  /// than overflowing horizontally onto a single line.
  static String _normalizeBlockMultiline(String tex) {
    if (!tex.contains(r'\\') || tex.contains(r'\begin{')) {
      return tex;
    }
    return '\\begin{gathered}\n$tex\n\\end{gathered}';
  }
}
