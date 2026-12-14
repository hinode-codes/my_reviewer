import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';

abstract interface class ITranscriptionWriteRepository {
  Future<ScannedDocumentTranscriptionModel> saveTranscription({
    required String groupId,
    required String docId,
    required String content,
    String? jsonlContent,
    required int timeMsToTranscribe,
    required int timeMsToRead,
    required int wordCount,
    String ext = 'txt',

    /// Runs inside the same transaction, after the row is written. If it
    /// throws, the row is rolled back and the file journal deletes the file.
    Future<void> Function()? alongside,
  });

  Future<void> updateTranscriptionContent({
    required String docId,
    required String content,
    required String jsonlContent,
    required int timeMsToRead,
    required int wordCount,
  });
  Future<void> deleteByDocId(String docId);
}
