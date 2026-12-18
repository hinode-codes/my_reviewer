// lib/src/features/learn/services/quiz_source_inspector.dart
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';

class QuizSourceSummary {
  const QuizSourceSummary({
    required this.pageCount,
    required this.untranscribedCount,
  });

  final int pageCount;
  final int untranscribedCount;
}

class QuizSourceInspector {
  QuizSourceInspector({
    required IScannedDocumentReadRepository documentReadRepository,
    required ITranscriptionReadRepository transcriptionReadRepository,
  }) : _documentReadRepo = documentReadRepository,
       _transcriptionReadRepo = transcriptionReadRepository;

  final IScannedDocumentReadRepository _documentReadRepo;
  final ITranscriptionReadRepository _transcriptionReadRepo;

  Future<QuizSourceSummary> inspect(QuizGenerationSource source) async {
    if (source.tempImagePaths.isNotEmpty) {
      return QuizSourceSummary(
        pageCount: source.tempImagePaths.length,
        untranscribedCount: source.tempImagePaths.length,
      );
    }

    if (source.docIds.isNotEmpty) {
      var untranscribed = 0;
      for (final docId in source.docIds) {
        if (!await _transcriptionReadRepo.hasTranscription(docId)) {
          untranscribed++;
        }
      }
      return QuizSourceSummary(
        pageCount: source.docIds.length,
        untranscribedCount: untranscribed,
      );
    }

    final groupId = source.sourceGroupId;
    if (groupId == null || groupId.trim().isEmpty) {
      return const QuizSourceSummary(pageCount: 0, untranscribedCount: 0);
    }

    final (docs, transcriptions) = await (
      _documentReadRepo.getScannedDocumentsByGroupId(groupId),
      _transcriptionReadRepo.getByGroupId(groupId),
    ).wait;

    final transcribedDocIds = {for (final t in transcriptions) t.docId};
    final untranscribed = docs
        .where((d) => !transcribedDocIds.contains(d.id))
        .length;

    return QuizSourceSummary(
      pageCount: docs.length,
      untranscribedCount: untranscribed,
    );
  }
}
