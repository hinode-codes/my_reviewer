import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/html_markdown_extension.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/illegible_markdown_extension.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/latex_markdown_extension.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/lettered_list_markdown_extension.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/transcription_markdown_extension.dart';

/// Unified Markdown + LaTeX renderer used across all transcription states.
class TranscriptionMarkdownBody extends StatelessWidget {
  const TranscriptionMarkdownBody({
    super.key,
    required this.data,
    this.muted = false,
    this.extraExtensions = const [],
    this.trailing,
    this.onTapLink,
    this.selectable = false,
  });

  final String data;

  final bool selectable;

  /// Dims body text for partial outputs in cancelled/failed states.
  final bool muted;

  /// Per-callsite extensions (e.g., interactive `[illegible]` handler,
  /// streaming cursor) given priority over [defaultExtensions].
  final List<TranscriptionMarkdownExtension> extraExtensions;

  /// Optional widget rendered immediately below the Markdown body.
  final Widget? trailing;

  final MarkdownTapLinkCallback? onTapLink;

  static List<TranscriptionMarkdownExtension> defaultExtensions = [
    LatexMarkdownExtension(),
    LetteredListMarkdownExtension(),
    HtmlMarkdownExtension(),
    IllegibleMarkdownExtension(),
  ];

  @override
  Widget build(BuildContext context) {
    // Deduplicate by runtimeType so an override in extraExtensions (such as
    // IllegibleMarkdownExtension with an onTap handler) cleanly replaces the
    // default instance without running transformData or syntaxes twice.
    final seenTypes = <Type>{};
    final activeExtensions = <TranscriptionMarkdownExtension>[
      for (final ext in [...extraExtensions, ...defaultExtensions])
        if (seenTypes.add(ext.runtimeType)) ext,
    ];

    var processedData = data;
    for (final ext in activeExtensions) {
      processedData = ext.transformData(processedData);
    }

    final blockSyntaxes = <md.BlockSyntax>[
      for (final ext in activeExtensions) ...ext.blockSyntaxes,
    ];
    final inlineSyntaxes = <md.InlineSyntax>[
      for (final ext in activeExtensions) ...ext.inlineSyntaxes,
    ];
    final builders = <String, MarkdownElementBuilder>{
      for (final ext in activeExtensions.reversed) ...ext.builders,
    };
    final bulletBuilder = activeExtensions
        .map((ext) => ext.bulletBuilder)
        .nonNulls
        .firstOrNull;

    final body = MarkdownBody(
      data: processedData,
      extensionSet: md.ExtensionSet.gitHubWeb,
      // Keep false: callers wrap this in a SelectionArea (or nothing), and
      // selectable: true here would nest selectables.
      selectable: false,
      blockSyntaxes: blockSyntaxes,
      inlineSyntaxes: inlineSyntaxes,
      builders: builders,
      bulletBuilder: bulletBuilder,
      onTapLink: onTapLink,
      styleSheet: _buildStyleSheet(context),
    );

    if (trailing == null) {
      return body;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [body, trailing!],
    );
  }

  MarkdownStyleSheet _buildStyleSheet(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final textColor = muted ? scheme.onSurface.withValues(alpha: 0.75) : null;

    TextStyle? withTone(TextStyle? style) =>
        textColor == null ? style : style?.copyWith(color: textColor);

    return MarkdownStyleSheet(
      p: textTheme.bodyLarge?.copyWith(
        height: TranscriptionUiConstants.transcriptionLineHeight,
        color: textColor,
      ),
      h1: withTone(textTheme.headlineMedium),
      h2: withTone(textTheme.headlineSmall),
      h3: withTone(textTheme.titleLarge),
      h4: withTone(textTheme.titleMedium),
      h5: withTone(textTheme.titleSmall),
      h6: withTone(textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
      listBullet: textTheme.bodyLarge?.copyWith(color: textColor),
      tableHead: textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      tableBody: textTheme.bodyMedium?.copyWith(color: textColor),
      tableBorder: TableBorder.all(color: scheme.outlineVariant, width: 1),
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      blockquote: textTheme.bodyLarge?.copyWith(
        height: TranscriptionUiConstants.transcriptionLineHeight,
        color: textColor,
      ),
      blockquoteDecoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: Border(left: BorderSide(color: scheme.primary, width: 3)),
      ),
      code: textTheme.bodyMedium?.copyWith(
        fontFamily: 'monospace',
        color: textColor,
      ),
      codeblockDecoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant, width: 1)),
      ),
    );
  }
}
