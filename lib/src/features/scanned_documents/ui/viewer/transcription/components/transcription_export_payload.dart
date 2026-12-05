import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/shared/models/export/export_payload.dart';
import 'package:my_reviewer/src/shared/utils/file_name_utils.dart';

/// File name used when the document has no name.
const _transcriptionFileBaseName = 'transcription';
const _markdownExtension = '.md';

extension PageTranscriptionSucceededExport on PageTranscriptionSucceeded {
  /// The only transcription-specific part of exporting: which text is
  /// exported and what the file is called. Everything else is shared.
  ExportPayload toExportPayload({String? docName}) {
    return TextExportPayload.markdown(
      text: markdown,
      fileName: safeFileName(
        docName ?? _transcriptionFileBaseName,
        extension: _markdownExtension,
      ),
    );
  }
}
