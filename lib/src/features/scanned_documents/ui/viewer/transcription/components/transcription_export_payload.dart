import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/image_aspect_ratio_cache.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_builder.dart';
import 'package:my_reviewer/src/shared/models/export/export_payload.dart';
import 'package:my_reviewer/src/shared/utils/file_name_utils.dart';

/// File name used when the document has no name.
const _transcriptionFileBaseName = 'transcription';
const _svgExtension = '.svg';

extension PageTranscriptionSucceededExport on PageTranscriptionSucceeded {
  /// The only transcription-specific part of exporting: the rendered SVG,
  /// extracted overlay text for copy, and what the file is called.
  ExportPayload toExportPayload({
    String? docName,
    required OcrSvgPalette palette,
    double aspectRatio = ImageAspectRatioCache.fallbackAspectRatio,
  }) {
    final items = OcrSvgBuilder.parseItems(content);

    return SvgExportPayload(
      svg: OcrSvgBuilder.buildSvg(
        items: items,
        palette: palette,
        aspectRatio: aspectRatio,
      ),
      plainText: OcrSvgBuilder.extractOverlayText(content),
      fileName: safeFileName(
        docName ?? _transcriptionFileBaseName,
        extension: _svgExtension,
      ),
    );
  }
}
