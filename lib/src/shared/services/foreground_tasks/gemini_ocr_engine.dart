import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:googleai_dart/googleai_dart.dart' hide TimeoutException, File;
import 'package:my_reviewer/src/features/scanned_documents/utils/strings.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_prompt.dart';

class OcrStreamSession {
  OcrStreamSession({required this.stream, required this._onCancel});

  final Stream<String> stream;
  final Future<void> Function() _onCancel;
  Future<void>? _cancelling;

  /// Idempotent stream teardown safe to call from status watchers and onDestroy.
  Future<void> cancel() => _cancelling ??= Future.sync(_onCancel);
}

class GeminiOcrEngine {
  GeminiOcrEngine({required AppSettingsService settings})
    : _settings = settings,
      _client = GoogleAIClient(
        config: GoogleAIConfig.googleAI(
          authProvider: ApiKeyProvider(settings.effectiveAiToken),
          timeout: geminiRequestTimeout,
        ),
      );

  final AppSettingsService _settings;
  final GoogleAIClient _client;

  OcrStreamSession startTranscription({
    required String absoluteImagePath,
    String? prefillText,
  }) {
    StreamSubscription<String>? sub;
    var cancelledBeforeStart = false;

    late final OcrStreamSession session;
    session = OcrStreamSession(
      stream: _runStream(
        absoluteImagePath: absoluteImagePath,
        prefillText: prefillText,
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
    required String absoluteImagePath,
    required String? prefillText,
    required bool Function() isCancelled,
    required void Function(StreamSubscription<String>) attachSubscription,
    required Future<void> Function() cancelSession,
  }) async* {
    var generating = false;
    var finished = false;

    try {
      final imageBytes = await _prepareImage(absoluteImagePath);
      logger.info("Prefill text: $prefillText");

      if (isCancelled()) return;

      final hasPrefill = prefillText != null && prefillText.isNotEmpty;
      final userInstruction = hasPrefill
          ? '$ocrInstruction\n\nContinue immediately after these already-output lines without repeating them:\n$prefillText'
          : ocrInstruction;

      var receivedFirstChunk = false;
      generating = true;
      logger.info("\nInit streamGenerateContent()...");

      final controller = StreamController<String>();

      final sub = _client.models
          .streamGenerateContent(
            model: _settings.transcriptionModel,
            request: _buildRequest(
              userInstruction: userInstruction,
              imageBytes: imageBytes,
            ),
          )
          .map((response) => response.text ?? "")
          .where((chunk) => chunk.isNotEmpty)
          .timeout(
            OcrEngineConfig.firstTokenTimeout,
            onTimeout: (sink) {
              logger.info("TIMED OUT!");
              if (!receivedFirstChunk) {
                sink.addError(
                  TimeoutException(
                    "OCR engine produced no tokens within ${OcrEngineConfig.firstTokenTimeout.inMinutes}m",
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
          logger.info("Stopping once...");
          await cancelSession().timeout(
            const Duration(seconds: 5),
            onTimeout: () => logger.info("stopOnce() timed out!"),
          );
          logger.info("Stopped once");
        } catch (_) {}
      }
    }
  }

  Future<Uint8List> _prepareImage(String absoluteImagePath) async {
    final file = File(absoluteImagePath);
    final originalBytes = await file.length();

    final compressed = await FlutterImageCompress.compressWithFile(
      absoluteImagePath,
      minWidth: OcrEngineConfig.maxImageDimension,
      minHeight: OcrEngineConfig.maxImageDimension,
      quality: OcrEngineConfig.jpegQuality,
    );

    final bytes = compressed ?? await file.readAsBytes();
    logger.info(
      '\n[OCR] Image prepared (${bytes.length ~/ 1024} KB) compared to original: ${originalBytes ~/ 1024}KB',
    );
    return bytes;
  }

  GenerateContentRequest _buildRequest({
    required String userInstruction,
    required Uint8List imageBytes,
  }) {
    return GenerateContentRequest(
      systemInstruction: Content(
        parts: [TextPart(_settings.transcriptionPrompt)],
      ),
      generationConfig: GenerationConfig(
        temperature: 0.0,
        thinkingConfig: ThinkingConfig(
          thinkingLevel: ThinkingLevel.high,
          includeThoughts: false,
        ),
        mediaResolution: MediaResolutionLevel.high,
      ),
      contents: [
        Content(
          role: 'user',
          parts: [
            InlineDataPart(Blob.fromBytes(ocrImageMimeType, imageBytes)),
            TextPart(userInstruction),
          ],
        ),
      ],
    );
  }

  void dispose() {
    _client.close();
  }
}
