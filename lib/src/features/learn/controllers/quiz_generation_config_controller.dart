import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_submit_status.dart';
import 'package:my_reviewer/src/features/learn/repositories/i_quiz_job_queue.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_inspector.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

/// State of the "generate questions" options screen, and the act of queueing the job.
class QuizGenerationConfigController extends ChangeNotifier {
  QuizGenerationConfigController({
    required this.source,
    required this.questionCount,
    required this.deckName,
  }) : _queue = getIt(),
       _inspector = getIt() {
    if (source.usesPages) {
      unawaited(_loadSummary());
    }
  }

  final QuizGenerationSource source;

  /// From Settings. Fixed for this screen: changing it is a Settings action.
  final int questionCount;

  /// The universal deck name chosen on the first screen of the create flow.
  /// Ignored when appending to an existing deck.
  final String deckName;

  final IQuizJobQueue _queue;
  final QuizSourceInspector _inspector;

  final instructionsController = TextEditingController();

  // Replaced, never mutated, so a widget selecting it rebuilds on change.
  Set<QuestionKind> _kinds = Set.unmodifiable(QuestionKind.values);
  Set<QuestionKind> get kinds => _kinds;

  /// Null means any difficulty.
  QuestionDifficulty? _difficulty;
  QuestionDifficulty? get difficulty => _difficulty;

  QuizSourceSummary? _summary;
  QuizSourceSummary? get summary => _summary;

  QuizSubmitStatus _submitStatus = QuizSubmitStatus.idle;
  QuizSubmitStatus get submitStatus => _submitStatus;

  bool _disposed = false;

  /// A new deck takes the universal name; appending to an existing one has none.
  bool get namesNewDeck => source.targetDeckId == null;

  bool get canSubmit => _kinds.isNotEmpty && _buildPayload().hasAnySource;

  void toggleKind(QuestionKind kind) {
    final next = {..._kinds};

    if (!next.remove(kind)) {
      next.add(kind);
    }

    // At least one kind must stay selected.
    if (next.isEmpty) {
      return;
    }

    _kinds = Set.unmodifiable(next);
    notifyListeners();
  }

  void setDifficulty(QuestionDifficulty? value) {
    if (value == _difficulty) {
      return;
    }

    _difficulty = value;
    notifyListeners();
  }

  Future<void> submit() async {
    if (!canSubmit || _submitStatus == QuizSubmitStatus.submitting) {
      return;
    }

    _submitStatus = QuizSubmitStatus.submitting;
    notifyListeners();

    try {
      await _queue.enqueue(_buildPayload());
      _submitStatus = QuizSubmitStatus.submitted;
    } catch (error) {
      logger.error('Could not queue quiz generation: $error');
      _submitStatus = QuizSubmitStatus.failed;
    }

    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> _loadSummary() async {
    try {
      final summary = await _inspector.inspect(source);

      if (_disposed) {
        return;
      }

      _summary = summary;
      notifyListeners();
    } catch (error) {
      // The summary is advice only; the screen works without it.
      logger.error('Could not inspect quiz source: $error');
    }
  }

  QuizGenerationJobPayload _buildPayload() => QuizGenerationJobPayload(
    docIds: source.docIds,
    tempImagePaths: source.tempImagePaths,
    saveScannedDocuments: source.saveScannedDocuments,
    sourceGroupId: source.sourceGroupId,
    sourceText: source.sourceText,
    questionCount: questionCount,
    // In enum order so the job's prompt does not depend on tap order.
    allowedKinds: [
      for (final kind in QuestionKind.values)
        if (_kinds.contains(kind)) kind,
    ],
    difficulty: _difficulty,
    deckName: namesNewDeck ? _trimmedOrNull(deckName) : null,
    targetDeckId: source.targetDeckId,
    customInstructions: _trimmedOrNull(instructionsController.text),
  );

  static String? _trimmedOrNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  void dispose() {
    _disposed = true;
    instructionsController.dispose();
    super.dispose();
  }
}
