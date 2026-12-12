import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;

/// Pluggable syntax + builder bundle for [TranscriptionMarkdownBody].
///
/// Implement this to add new Markdown capabilities (LaTeX, streaming cursor,
/// `[illegible]` badges, lettered lists, custom blocks, etc.) without touching
/// any transcription view.
abstract class TranscriptionMarkdownExtension {
  const TranscriptionMarkdownExtension();

  /// Optional pre-processing transform applied to raw Markdown before parsing.
  String transformData(String data) => data;

  /// Custom block-level syntaxes registered with the Markdown parser.
  List<md.BlockSyntax> get blockSyntaxes => const [];

  /// Custom inline-level syntaxes registered with the Markdown parser.
  List<md.InlineSyntax> get inlineSyntaxes => const [];

  /// Element tag -> widget builder mappings for custom syntax nodes.
  Map<String, MarkdownElementBuilder> get builders => const {};

  /// Optional custom list bullet/number builder. The first non-null builder
  /// across active extensions wins.
  MarkdownBulletBuilder? get bulletBuilder => null;
}
