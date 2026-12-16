// lib/src/features/learn/services/gemini_quiz_generator_engine.dart
import 'dart:async';

import 'package:googleai_dart/googleai_dart.dart' hide TimeoutException;
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_loader.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_ocr_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_prompt.dart';

class GeminiQuizGeneratorEngine {
  GeminiQuizGeneratorEngine({required String apiToken})
    : _client = GoogleAIClient(
        config: GoogleAIConfig.googleAI(
          authProvider: ApiKeyProvider(apiToken),
          timeout: geminiRequestTimeout,
        ),
      );

  final GoogleAIClient _client;

  static const _systemPrompt = '''
You are an expert educator generating high-yield study questions from provided study material.
Output ONLY JSON Lines (JSONL): one valid, self-contained JSON object per line, with no markdown code fences, no commentary, and no surrounding array.

Each line MUST match this exact schema:
{"kind":"multipleChoice"|"trueFalse","difficulty":"easy"|"medium"|"hard","category":"Short Topic Name","prompt":"Question text","explanation":"Concise explanation of why the answer is correct","options":[{"label":"Option text","isCorrect":true},{"label":"Distractor text","isCorrect":false}]}

Rules:
- Emit exactly one JSON object per line (no pretty-printing across multiple lines).
- Every question MUST have strictly ONE option with "isCorrect": true.
- "multipleChoice" questions MUST have 4 distinct, plausible options.
- "trueFalse" questions MUST have exactly 2 options: "True" and "False".
- Ground all questions strictly in the provided material.
- Mathematics & calculations:
  - Solve and verify every calculation step-by-step (using Python code execution when helpful) before emitting the JSON object.
  - Ensure distractors represent distinct, genuinely incorrect values or common conceptual mistakes—never mathematically equivalent forms of the correct answer (e.g., do not pair "0.5" and "1/2").
  - Format mathematical expressions in LaTeX using \$...\$ for inline math and \$\$...\$\$ for display equations.
  - Because the output is JSON, double-escape all LaTeX backslashes (e.g., write "\\\\frac{a}{b}", "\\\\times", "\\\\sqrt{x}", "\\\\theta", "\\\\neq") so backslashes are preserved after JSON parsing.
''';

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
            model: geminiQuizModel,
            request: GenerateContentRequest(
              systemInstruction: Content(parts: [TextPart(_systemPrompt)]),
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
