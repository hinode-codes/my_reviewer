import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/lettered_list_markdown.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/markdown/transcription_markdown_extension.dart';

/// Renders `- a.`, `- B.`, and `- iv.` list items with their original letter
/// or Roman numeral markers across all transcription views.
class LetteredListMarkdownExtension extends TranscriptionMarkdownExtension {
  const LetteredListMarkdownExtension();

  @override
  String transformData(String data) => LetteredListMarkdown.prepare(data);

  @override
  MarkdownBulletBuilder? get bulletBuilder =>
      LetteredListMarkdown.bulletBuilder;
}
