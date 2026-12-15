import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';

class QuizSourceSummary {
  const QuizSourceSummary({
    required this.pageCount,
    required this.untranscribedCount,
  });

  final int pageCount;

  /// Pages without a saved transcription. The job reads these from the
  /// page image instead, which is slower and sends more data.
  final int untranscribedCount;
}

class QuizSourceInspector {
  QuizSourceInspector({
    required this._documentDao,
    required this._transcriptionDao,
  });

  final ScannedDocumentDao _documentDao;
  final ScannedDocumentTranscriptionDao _transcriptionDao;

  Future<QuizSourceSummary> inspect(QuizGenerationSource source) async {
    final docIds = await _resolveDocIds(source);
    var untranscribed = 0;

    for (final docId in docIds) {
      if (await _transcriptionDao.getByDocId(docId) == null) {
        untranscribed++;
      }
    }

    return QuizSourceSummary(
      pageCount: docIds.length,
      untranscribedCount: untranscribed,
    );
  }

  Future<List<String>> _resolveDocIds(QuizGenerationSource source) async {
    if (source.docIds.isNotEmpty) {
      return source.docIds;
    }

    final groupId = source.sourceGroupId;
    if (groupId == null || groupId.trim().isEmpty) {
      return const [];
    }

    final docs = await _documentDao.getDocumentsForGroup(groupId);
    return [for (final doc in docs) doc.id];
  }
}