import 'dart:convert';
import 'dart:typed_data';

import 'package:my_reviewer/src/shared/models/export/export_action.dart';

const _markdownMimeType = 'text/markdown';
const _plainTextMimeType = 'text/plain';
const _svgMimeType = 'image/svg+xml';

/// Something the person can save, copy or share, described independently of
/// the screen it came from. A screen builds one of these and hands it to
/// `presentExport`; nothing downstream knows whether it is a transcription,
/// a note or anything else.
///
/// Sealed on purpose: adding a payload kind (e.g. binary) makes every `switch`
/// over it, such as the one in `ExportService`, fail to compile until handled.
sealed class ExportPayload {
  const ExportPayload({
    required this.fileName,
    required this.mimeType,
    this.fallbackMimeTypes = const [],
  });

  final String fileName;
  final String mimeType;

  /// Extra types the save dialog may offer besides [mimeType].
  final List<String> fallbackMimeTypes;

  List<String> get mimeTypesFilter => [mimeType, ...fallbackMimeTypes];

  Uint8List get bytes;

  /// Actions to offer, in display order.
  List<ExportAction> get supportedActions => const [
    ExportAction.download,
    ExportAction.share,
  ];
}

final class TextExportPayload extends ExportPayload {
  const TextExportPayload({
    required this.text,
    required super.fileName,
    required super.mimeType,
    super.fallbackMimeTypes,
  });

  factory TextExportPayload.markdown({
    required String text,
    required String fileName,
  }) {
    return TextExportPayload(
      text: text,
      fileName: fileName,
      mimeType: _markdownMimeType,
      fallbackMimeTypes: const [_plainTextMimeType],
    );
  }

  final String text;

  @override
  Uint8List get bytes => Uint8List.fromList(utf8.encode(text));

  /// Only text can be copied as text.
  @override
  List<ExportAction> get supportedActions => const [
    ExportAction.download,
    ExportAction.copy,
    ExportAction.share,
  ];
}

final class SvgExportPayload extends ExportPayload {
  const SvgExportPayload({
    required this.svg,
    required this.plainText,
    required super.fileName,
    super.fallbackMimeTypes,
  }) : super(mimeType: _svgMimeType);

  /// Full `<svg>...</svg>` document written for download / share actions.
  final String svg;

  /// Extracted overlayed text copied to the clipboard on [ExportAction.copy].
  final String plainText;

  @override
  Uint8List get bytes => Uint8List.fromList(utf8.encode(svg));

  @override
  List<ExportAction> get supportedActions => const [
    ExportAction.download,
    ExportAction.copy,
    ExportAction.share,
  ];
}
