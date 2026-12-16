// lib/src/features/learn/services/gemini_quiz_generator_engine.dart
import 'dart:async';

import 'package:googleai_dart/googleai_dart.dart' hide TimeoutException;
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_loader.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_ocr_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_prompt.dart';

class GeminiQuizGeneratorEngine {
  GeminiQuizGeneratorEngine({required AppSettingsService settings})
    : _settings = settings,
      _client = GoogleAIClient(
        config: GoogleAIConfig.googleAI(
          authProvider: ApiKeyProvider(settings.effectiveAiToken),
          timeout: geminiRequestTimeout,
        ),
      );

  final AppSettingsService _settings;
  final GoogleAIClient _client;

  OcrStreamSession startGeneration({
    required QuizGenerationJobPayload payload,
    required PreparedQuizMaterial material,
    required int remainingCount,
    String? prefillLines,
  }) {
    StreamSubscription<String>? sub;
    var cancelledBeforeStart = false;

    late final OcrStreamSession session;
    session = OcrStreamSession(
      stream: _runStream(
        payload: payload,
        material: material,
        remainingCount: remainingCount,
        prefillLines: prefillLines,
        isCancelled: () => cancelledBeforeStart,
        attachSubscription: (s) => sub = s,
        cancelSession: () => session.cancel(),
      ),
      onCancel: () async {
        cancelledBeforeStart = true;
        await sub?.cancel();
      },
    );

    return session;
  }

  Stream<String> _runStream({
    required QuizGenerationJobPayload payload,
    required PreparedQuizMaterial material,
    required int remainingCount,
    required String? prefillLines,
    required bool Function() isCancelled,
    required void Function(StreamSubscription<String>) attachSubscription,
    required Future<void> Function() cancelSession,
  }) async* {
    var generating = false;
    var finished = false;

    try {
      if (isCancelled()) return;

      final instruction = _buildUserInstruction(
        payload: payload,
        material: material,
        remainingCount: remainingCount,
        prefillLines: prefillLines,
      );

      final parts = <Part>[
        for (final img in material.images)
          InlineDataPart(Blob.fromBytes(img.mimeType, img.bytes)),
        TextPart(instruction),
      ];

      var receivedFirstChunk = false;
      generating = true;

      final controller = StreamController<String>();

      final sub = _client.models
          .streamGenerateContent(
            model: _settings.quizGenerationModel,
            request: GenerateContentRequest(
              systemInstruction: Content(
                parts: [TextPart(_settings.quizGenerationPrompt)],
              ),
              generationConfig: GenerationConfig(
                temperature: 0.2,
                thinkingConfig: ThinkingConfig(
                  thinkingLevel: ThinkingLevel.high,
                  includeThoughts: false,
                ),
              ),
              contents: [Content(role: 'user', parts: parts)],
            ),
          )
          .map((response) => response.text ?? '')
          .where((chunk) => chunk.isNotEmpty)
          .timeout(
            OcrEngineConfig.firstTokenTimeout,
            onTimeout: (sink) {
              if (!receivedFirstChunk) {
                sink.addError(
                  TimeoutException(
                    'Quiz generator produced no tokens within ${OcrEngineConfig.firstTokenTimeout.inMinutes}m',
                    OcrEngineConfig.firstTokenTimeout,
                  ),
                );
              }
            },
          )
          .listen(
            (chunk) {
              receivedFirstChunk = true;
              controller.add(chunk);
            },
            onError: (Object e, StackTrace st) {
              unawaited(cancelSession());
              if (!controller.isClosed) {
                controller.addError(e, st);
                unawaited(controller.close());
              }
            },
            onDone: () {
              if (!controller.isClosed) {
                unawaited(controller.close());
              }
            },
            cancelOnError: false,
          );

      attachSubscription(sub);

      yield* controller.stream;
      finished = true;
    } finally {
      if (generating && !finished) {
        try {
          await cancelSession().timeout(const Duration(seconds: 5));
        } catch (_) {}
      }
    }
  }

  String _buildUserInstruction({
    required QuizGenerationJobPayload payload,
    required PreparedQuizMaterial material,
    required int remainingCount,
    required String? prefillLines,
  }) {
    final kinds = payload.allowedKinds.isEmpty
        ? [QuestionKind.multipleChoice, QuestionKind.trueFalse]
        : payload.allowedKinds;
    final kindNames = kinds.map((k) => k.name).join(', ');

    final buf = StringBuffer()
      ..writeln('Generate $remainingCount unique study questions.')
      ..writeln('Allowed question kinds: $kindNames.');

    if (payload.difficulty != null) {
      buf.writeln('Target difficulty: ${payload.difficulty!.name}.');
    }
    if (payload.categoryName != null &&
        payload.categoryName!.trim().isNotEmpty) {
      buf.writeln('Use "${payload.categoryName!.trim()}" for "category".');
    }
    if (payload.customInstructions != null &&
        payload.customInstructions!.trim().isNotEmpty) {
      buf.writeln(
        'Additional instructions: ${payload.customInstructions!.trim()}',
      );
    }

    if (material.combinedText.trim().isNotEmpty) {
      buf
        ..writeln()
        ..writeln('Study Material:')
        ..writeln(material.combinedText.trim());
    }

    if (prefillLines != null && prefillLines.trim().isNotEmpty) {
      buf
        ..writeln()
        ..writeln(
          'Continue generating the remaining $remainingCount questions immediately after these already-generated JSONL lines without repeating them:',
        )
        ..writeln(prefillLines.trim());
    }

    return buf.toString();
  }

  void dispose() {
    _client.close();
  }
}
