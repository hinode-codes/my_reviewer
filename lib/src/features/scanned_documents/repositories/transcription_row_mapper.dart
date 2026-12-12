// transcription_row_mapper.dart
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

class TranscriptionRowMapper {
  const TranscriptionRowMapper();

  ScannedDocumentTranscriptionModel? maybeModel(
    ScannedDocumentTranscriptionsDbModelData? row,
  ) => row == null ? null : model(row);

  ScannedDocumentTranscriptionModel model(
    ScannedDocumentTranscriptionsDbModelData row,
  ) {
    return ScannedDocumentTranscriptionModel(
      id: row.id,
      docId: row.docId,
      ext: row.ext,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      timeMsToTranscribe: row.timeMsToTranscribe,
      timeMsToRead: row.timeMsToRead,
      wordCount: row.wordCount,
    );
  }

  List<ScannedDocumentTranscriptionModel> models(
    List<ScannedDocumentTranscriptionsDbModelData> rows,
  ) => [for (final row in rows) model(row)];
}
