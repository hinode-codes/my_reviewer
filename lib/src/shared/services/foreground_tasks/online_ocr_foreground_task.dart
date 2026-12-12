import 'dart:async';
import 'dart:typed_data';
import "dart:io";

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:googleai_dart/googleai_dart.dart' hide TimeoutException, File;
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/strings.dart';
import 'package:my_reviewer/src/locators/background_locator.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_cancelled_exception.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/utils/retry.dart';

// Sent with every page. Keep the example blocks flush left: leading spaces
// inside a multiline string are sent to the model as-is.
const String ocrTranscriptionPrompt = r'''
Transcribe this handwritten page into Markdown.
Output ONLY the Markdown transcription—no commentary and no ``` code fences.

1. Core Accuracy
- Transcribe strictly what is written. Never invent, guess, autocomplete, or fix spelling or grammar.
- If a word or part of a word cannot be read, write `[illegible]` in its place. If a whole line cannot be read, write `[illegible]` for that line.

2. Tables (HIGHEST LAYOUT PRIORITY — Check First)
- Whenever words, numbers, or phrases are arranged in aligned vertical columns or aligned rows of sections across 2 or more rows (even without drawn grid lines), output a Markdown table with one table row per handwritten row.
- Check for tables FIRST before applying any blank-line or side-note rules.
- Table formatting requirements (strict):
  - Always put a blank line BEFORE the table and a blank line AFTER the table.
  - NEVER put blank lines between rows inside the table.
  - Every row in the table (header row, `|---|` separator row, and every data row) MUST have the exact same number of `|` columns.
  - If a cell wraps onto a second line within the same row, join it inside that same cell using `<br>`—never split it into a new row or blank line.
  - If no column header is written, leave the header row empty (`| | |`). Never invent header text.
- Medicine tables: entries formatted as `letter, number, letter` (for example: `O, 5, R` or `E, 6, G`) are gondola locations. The middle value is always a number—if the number is unrecognizable or looks like a `G`, mark it `[illegible]` (for example: `E, [illegible], G`).

Example A (no written header):
hello    there
hi       there

Becomes:
|       |       |
|-------|-------|
| hello | there |
| hi    | there |

Example B (with written headers and wrapped cell):
Drug         Location     Notes
Amoxicillin  E, [illegible], G  Take 3x daily
                                after meals
Paracetamol  O, 5, R      For fever

Becomes:
| Drug | Location | Notes |
|---|---|---|
| Amoxicillin | E, [illegible], G | Take 3x daily<br>after meals |
| Paracetamol | O, 5, R | For fever |

3. Blank Lines Between Separate Lines (Non-Table / Non-List Text)
- Outside of tables and bullet lists, Markdown collapses single newlines into one continuous line.
- ALWAYS separate vertically stacked lines or blocks with a blank line (two newlines) whenever the lower line is a separate item, note, label, or standalone phrase.
- ONLY join lines with a space when they clearly form one wrapped sentence or continuous phrase.

Example:
First standalone line
Second standalone line
A longer sentence that wraps
onto the next line

Becomes:
First standalone line

Second standalone line

A longer sentence that wraps onto the next line

4. Same-Row Context & Superscript Continuations (Non-Table Rows Only)
- Only when a row is NOT part of a multi-row table, inspect text positioned further to the right on the same visual row (across a wide horizontal gap) and judge what it belongs to:
  - **Small / raised continuation from the row above:** Writers often squeeze small or superscript-like words on the right side of a lower row to finish a phrase or note from the row *above*. Attach ONLY those squeezed words to the item **above**—keep the new text on the left of the lower row completely separate as its own item/paragraph.
  - **Related qualifier or note for the same row:** If the right-side text describes, qualifies, or adds a value/remark to the left-side item on that same row, keep it grouped directly with that left-side item (as a bullet under it if it is a definition, or in the next paragraph directly below it).
  - **Unrelated side note:** Transcribe left-to-right separated by a blank line, never merged into one sentence.

5. Definitions and Descriptions
- When a term is followed by a dash and description (`Term - description`), format the term in bold on its own line (`**Term**`), followed by a blank line, and put the description as a Markdown bullet item (`- description`).
- Append any subsequent indented `- description` lines below it—as well as any related far-right note on that row (or small superscript continuation squeezed onto the right of the next row)—to that same bullet list.
- Any new `Term - description` on the left ALWAYS starts a new `**Term**` separated by a blank line.

Example 1:
Hello - description
- description again
hi there - description

Becomes:
**Hello**

- description
- description again

**hi there**

- description

Example 2 (far-right related note on the same row):
Bio ref -  Biological refrigerator                                                         *2.8 lang dapat

Becomes:
**Bio ref**

- Biological refrigerator
- *2.8 lang dapat

Example 3 (small superscript continuation from above sitting on the next row):
Bio ref - Biological refrigerator          *2.8
Freezer - For frozen vaccines              ^lang dapat

Becomes:
**Bio ref**

- Biological refrigerator
- *2.8 lang dapat

**Freezer**

- For frozen vaccines

6. Lists and Staggered Steps
- Format handwritten bullets or numbering into a renderable Markdown list, keeping the exact written marker as-is (e.g., if it starts with a letter like `a.`, keep `a.`).
- Format staggered or indented numbered steps top-down as a renderable Markdown list separated by blank lines, keeping the exact written numbers as the list markers (do not renumber starting from 1).
- If a step has a parenthetical note beside it that wraps onto lines below, keep the parenthetical note attached to that same list item.

Example:
STEP 2: Something text
            3: Text again            (some parenthesis
                                                  extending down)
              4: Text again here

Becomes:
STEP 2: Something text

3. Text again (some parenthesis extending down)

4. Text again here

7. Tree Structures
- Format tree-like diagrams, branching lines, or hierarchies as nested Markdown lists, with the parent as the top-level list item and child branches indented underneath.

Example:
Parent
 ├─ Child 1
 │   └─ Subchild
 └─ Child 2

Becomes:
- Parent
  - Child 1
    - Subchild
  - Child 2

8. Acronyms
- Order acronym definitions top-down and separate every letter definition with a blank line (two newlines) so each renders on its own line.

Example:
GREAT
G - def here
R - def here
E - def here
A - def here
T - def here

Becomes:
GREAT

G - def here

R - def here

E - def here

A - def here

T - def here

9. Reading Order & Side-by-Side Text Blocks
- Read the page top to bottom, and each visual line left to right.
- When multiple free-form text blocks sit side-by-side horizontally on a line and one or more blocks have words directly underneath them (isolated within that block's horizontal span, with blank space on the sides rather than forming a table row or a new full-width line), finish reading each block top-down—joining its wrapped continuation line(s) with a space—before moving left to right to the next block, and separate each block with a blank line.
- Do not apply this block-merging rule to tables, staggered numbered steps, tree structures, acronyms, or definition-description lists.

Example 1:
Date: January 5. 2026                Some notes here
Hi hi
Hoho                                 Scribbled notes here

Becomes:
Date: January 5. 2026

Some notes here

Hi hi

Hoho

Scribbled notes here

Example 2:
Hello there   Rx- may      Doctor November 16 - 18
                         laban           May hatdog

Becomes:
Hello there

Rx- may laban

Doctor November 16 - 18 May hatdog

10. Section Titles & Highlighted Words
- Written titles and headings become Markdown headings (`#`, `##`, `###`, ...) reflecting their visual prominence and logical hierarchy, with their content underneath.
- When headers appear consecutively (for example, a main title followed directly by a subtitle or subheading), step down the heading level (`#` followed by `##`, `##` followed by `###`).
- Words that are highlighted must be bold (`**word**`).
- Only if a highlighted word or phrase stands alone, with no other words or sentences near it, make it its own section heading instead of bold.
- Do not bold anything that is not highlighted (other than terms in Section 5).
''';
@pragma("vm:entry-point")
void startOcrForegroundTask() {
  FlutterForegroundTask.setTaskHandler(OcrForegroundTask());
}

class OcrForegroundTask extends TaskHandler {
  bool _isProcessing = false;
  int _current = 0;
  int _total = 0;
  int _completed = 0;
  final String userPrompt = ocrTranscriptionPrompt;
  final Duration firstTokenTimeout = const Duration(minutes: 10);
  final int maxImageDimension = 1280;
  final int jpegQuality = 96;
  final Duration retryBackoff = Duration(seconds: 10);

  /// Created in [onStart], closed in [onDestroy]. Null until then.
  GoogleAIClient? _client;

  // Wakes the worker when the queue changes (replaces polling).
  StreamSubscription<DateTime?>? _nextJobSubscription;
  StreamSubscription<int>? _countSubscription;

  /// Stops the Gemini stream currently generating, if any.
  /// Registered and cleared by [transcribeImage].
  Future<void> Function()? _stopNative;

  /// Fails the in-flight job's completer with a cancellation, so a stream
  /// that ends normally after a stop can never read as success.
  /// Registered and cleared by [_processNext].
  void Function()? _abortCurrentJob;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    logger.info("Calling onStart() in OcrForegroundTask");

    await setupBackgroundLocator();

    if (aiToken.isNotEmpty) {
      logger.info("Starting OcrForegroundTask...");

      _client = GoogleAIClient(
        config: GoogleAIConfig.googleAI(
          authProvider: ApiKeyProvider(aiToken),
          timeout: geminiRequestTimeout,
        ),
      );

      // start

      await getItBackground<IJobWriteRepository>().recoverStaleJobs(
        staleThreshold: Duration(seconds: 30),
      );

      final queuedCountStream = getItBackground<IJobReadRepository>()
          .watchQueuedCount()
          .asBroadcastStream();

      _countSubscription = queuedCountStream.listen(_processCountChange);
      await _processCountChange(await queuedCountStream.first);

      _nextJobSubscription = getItBackground<IJobReadRepository>()
          .watchNextRunAfter()
          .listen((_) {
            _wakeTimer?.cancel();
            _wakeTimer = null;
            unawaited(_processNext());
          });

      unawaited(_processNext());
    } else {
      logger.error(
        "Cannot start OcrForegroundTask because AI_TOKEN is empty. Run with --dart-define=AI_TOKEN=...",
      );

      await FlutterForegroundTask.stopService();
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(Comparable<DateTime> timestamp, bool isTimeout) async {
    final subscription = _nextJobSubscription;
    _nextJobSubscription = null;
    final subscription2 = _countSubscription;
    _countSubscription = null;

    _wakeTimer?.cancel();
    _wakeTimer = null;

    // Abort first, so the stream ending can't read as success and
    // mark a half-finished job as succeeded.
    _abortCurrentJob?.call();

    final stop = _stopNative;

    if (stop != null) {
      try {
        await stop();
      } catch (_) {}
    }

    _client?.close();
    _client = null;

    await subscription?.cancel();
    await subscription2?.cancel();
  }

  Future<void> _processCountChange(int count) async {
    _total = _current + count;

    final updateStatus = await FlutterForegroundTask.updateService(
      notificationText: "Transcribing $_current / $_total",
    );

    if (updateStatus is ServiceRequestFailure) {
      logger.info(updateStatus.error.toString());
    }
  }

  Timer? _wakeTimer;

  Future<void> _processNext() async {
    // Null subscription means onDestroy ran: do not start new work.
    if (_isProcessing || _nextJobSubscription == null) {
      return;
    }

    _isProcessing = true;

    JobModel? maybeJob;

    try {
      maybeJob = await getItBackground<IJobWriteRepository>().claimNextJob();
    } catch (err) {
      logger.error("Failed to get next job: $err");

      _isProcessing = false;

      return;
    }

    if (maybeJob == null) {
      try {
        final next = await getItBackground<IJobReadRepository>()
            .getNextRunAfter();

        if (next != null) {
          final wait = next.difference(DateTime.now());
          const minWait = Duration(milliseconds: 500);

          _wakeTimer?.cancel();
          _wakeTimer = Timer(wait < minWait ? minWait : wait, _processNext);

          return;
        }

        logger.info("No more jobs");
        await FlutterForegroundTask.stopService();
      } finally {
        _isProcessing = false;
      }

      return;
    }

    final job = maybeJob;
    _wakeTimer?.cancel();
    _wakeTimer = null;

    StreamSubscription<String>? chunkSubscription;
    final jobDone = Completer<void>();
    jobDone.future.ignore();

    void abort() {
      if (!jobDone.isCompleted) {
        jobDone.completeError(JobCancelledException(job.id));
      }
    }

    _abortCurrentJob = abort;

    final statusSubscription = getItBackground<IJobReadRepository>()
        .watchJobStatus(job.id)
        .listen((status) {
          final isStillOurs =
              status == JobStatus.running || status == JobStatus.succeeded;

          if (!isStillOurs) {
            // Stop the stream first; Dart-side unwinding follows.
            final stop = _stopNative;

            if (stop != null) {
              unawaited(stop().catchError((_) {}));
            }

            unawaited(chunkSubscription?.cancel());

            abort();
          }
        });

    logger.info("Processing ${job.id.toString()}");

    _current = _completed + 1;
    final buffer = StringBuffer(job.partialOutput ?? "");
    final baseElapsedMs = job.elapsedMs;
    final stopwatch = Stopwatch()..start();
    int currentElapsedMs() => baseElapsedMs + stopwatch.elapsedMilliseconds;

    Timer heartbeatTimer = Timer.periodic(const Duration(milliseconds: 1000), (
      _,
    ) {
      unawaited(
        getItBackground<IJobWriteRepository>()
            .checkpoint(jobId: job.id, elapsedMs: currentElapsedMs())
            .catchError((_) => true),
      );
    });

    try {
      final payload = OcrJobPayload.fromRawJson(job.payload);

      final updateStatus = await FlutterForegroundTask.updateService(
        notificationText: "Transcribing $_current / $_total",
        notificationInitialRoute: DocsPageViewerTranscriptionRouteData(
          groupId: payload.groupId,
          docId: payload.docId,
        ).location,
      );

      if (updateStatus is ServiceRequestFailure) {
        logger.info(updateStatus.error.toString());
      }

      final doc = await getItBackground<ScannedDocumentDao>().getDocument(
        payload.docId,
      );
      final absoluteImagePath = getItBackground<GroupStorageLayout>()
          .pageAbsolutePath(doc.groupId, doc.id, doc.ext);

      final client = _client;

      if (client == null) {
        throw StateError("Gemini client is not initialised");
      }

      if (!await getItBackground<IJobWriteRepository>().checkpoint(
        jobId: job.id,
        elapsedMs: currentElapsedMs(),
      )) {
        logger.info("Transcription has been cancelled");

        return;
      }

      final rawStream = transcribeImage(
        absoluteImagePath: absoluteImagePath,
        prefillText: job.partialOutput,
        client: client,
      );

      chunkSubscription = rawStream.listen(
        (chunk) async {
          try {
            chunkSubscription?.pause();
            logger.info("PAUSED!");
            buffer.write(chunk);
            logger.info("Received chunk! $chunk");

            final stillActive = await getItBackground<IJobWriteRepository>()
                .checkpoint(
                  jobId: job.id,
                  partialOutput: buffer.toString(),
                  elapsedMs: currentElapsedMs(),
                );

            if (!stillActive && !jobDone.isCompleted) {
              jobDone.completeError(JobCancelledException(job.id));
              await chunkSubscription?.cancel();
            } else {
              logger.info("Resuming!");
              chunkSubscription?.resume();
            }
          } catch (e) {
            if (!jobDone.isCompleted) {
              jobDone.completeError(e);
            }
          }
        },
        onDone: () {
          if (!jobDone.isCompleted) {
            jobDone.complete();
          }
        },
        onError: (e) {
          if (!jobDone.isCompleted) {
            jobDone.completeError(e);
          }
        },
        cancelOnError: true,
      );

      await jobDone.future;

      final finalOutput = buffer.toString();
      final elapsedMs = currentElapsedMs();
      final wordCount = countWords(finalOutput);

      logger.info(payload);

      // Must run before markSucceeded: the controller reads the transcription
      // row as soon as the job flips to succeeded.
      await getItBackground<ITranscriptionWriteRepository>().saveTranscription(
        groupId: payload.groupId,
        docId: payload.docId,
        content: finalOutput,
        timeMsToTranscribe: elapsedMs,
        timeMsToRead: estimateReadTimeMs(wordCount),
        wordCount: wordCount,
        ext: payload.ext,
        alongside: () async {
          final marked = await getItBackground<IJobWriteRepository>()
              .markSucceeded(
                job.id,
                // already succeeded :) remove
                finalOutput: "",
                elapsedMs: elapsedMs,
              );

          // markSucceeded only matches a running job. If it was cancelled while
          // the last chunk was in flight, throwing rolls back the transcription
          // row and its file instead of leaving them orphaned.
          if (!marked) {
            throw JobCancelledException(job.id);
          }
        },
      );

      _completed += 1;

      logger.info("SUCCESS!");
    } on JobCancelledException {
      logger.info("Transcription has been cancelled");
      await getItBackground<IJobWriteRepository>().savePartialOutput(
        jobId: job.id,
        partialOutput: buffer.toString(),
        elapsedMs: currentElapsedMs(),
      );
    } catch (error) {
      final terminalError = error.toString();

      logger.error("Error transcribing $terminalError");
      logger.info("ATTEMPTS BEFORE RETRY: ${job.attempts}");

      final partialOuput = buffer.toString();

      await getItBackground<IJobWriteRepository>().recordFailure(
        jobId: job.id,
        errorMessage: terminalError,
        retryDelay: computeRetryDelay(
          attempt: job.attempts,
          baseDelay: retryBackoff,
          maxDelay: const Duration(minutes: 2),
        ),
        partialOutput: partialOuput,
        elapsedMs: partialOuput.isEmpty
            ? 0 // reset if no value yet
            : currentElapsedMs(),
      );

      final updateStatus = await FlutterForegroundTask.updateService(
        notificationText: "Failed because: $terminalError",
        notificationInitialRoute: DocsRouteData().location,
      );

      if (updateStatus is ServiceRequestFailure) {
        logger.error(updateStatus.error.toString());
      }
    } finally {
      heartbeatTimer.cancel();
      stopwatch.stop();
      await chunkSubscription?.cancel().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          logger.info("Chunk Subcription cancellation exceeded 5 seconds!");
        },
      );
      await statusSubscription.cancel();

      // Only clear our own hook: a later job may have registered its own.
      if (identical(_abortCurrentJob, abort)) {
        _abortCurrentJob = null;
      }

      _isProcessing = false;

      unawaited(_processNext());
    }
  }

  GenerateContentRequest _buildRequest({
    required String userInstruction,
    required Uint8List imageBytes,
  }) {
    return GenerateContentRequest(
      systemInstruction: Content(parts: [TextPart(ocrTranscriptionPrompt)]),
      generationConfig: GenerationConfig(
        temperature: 0.1,
        thinkingConfig: ThinkingConfig(
          thinkingLevel: ThinkingLevel.high,
          includeThoughts: false,
        ),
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

  Stream<String> transcribeImage({
    required String absoluteImagePath,
    String? prefillText,
    required GoogleAIClient client,
  }) async* {
    StreamSubscription<String>? sub;
    Future<void>? stopping;

    // One-shot: the status listener, onDestroy and the finally below share a
    // single cancel. A variable (not a local function) so the identity check
    // in the finally compares the same closure object.
    //
    // Cancelling the subscription does not emit onDone, so the stream below
    // never ends by itself after a stop. That is safe only because every
    // caller of a stop also aborts the job (jobDone) and cancels the chunk
    // subscription, which unwinds this generator through its finally.
    Future<void> stopOnce() =>
        stopping ??= Future.sync(() async => await sub?.cancel());

    _stopNative = stopOnce;

    var generating = false;
    var finished = false;
    try {
      final imageBytes =
          (await FlutterImageCompress.compressWithFile(
            absoluteImagePath,
            minWidth: maxImageDimension,
            minHeight: maxImageDimension,
            quality: jpegQuality,
          )) ??
          await File(absoluteImagePath).readAsBytes();

      logger.info(
        '\n[OCR] Image prepared (${imageBytes.length ~/ 1024} KB) compared to original: ${(await File(absoluteImagePath).readAsBytes()).length ~/ 1024}KB',
      );
      logger.info("Prefill text: $prefillText");

      final hasPrefill = prefillText != null && prefillText.isNotEmpty;
      final userInstruction = hasPrefill
          ? '$ocrInstruction\n\nContinue transcribing immediately after the following already-transcribed text without repeating it:\n$prefillText'
          : ocrInstruction;

      // A cancel that landed before generation started had nothing to
      // stop, so do not start the request at all.
      if (stopping != null) {
        return;
      }

      var receivedFirstChunk = false;
      generating = true;

      logger.info("\nInit streamGenerateContent()...");

      final controller = StreamController<String>();

      sub = client.models
          .streamGenerateContent(
            model: geminiOcrModel,
            request: _buildRequest(
              userInstruction: userInstruction,
              imageBytes: imageBytes,
            ),
          )
          .map((response) => response.text ?? "")
          .where((chunk) => chunk.isNotEmpty)
          .timeout(
            firstTokenTimeout,
            onTimeout: (sink) {
              logger.info("TIMED OUT!");

              if (!receivedFirstChunk) {
                sink.addError(
                  TimeoutException(
                    "OCR engine produced no tokens within ${firstTokenTimeout.inMinutes}m",
                    firstTokenTimeout,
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
              unawaited(
                sub?.cancel() ?? Future<void>.value(),
              ); // fire-and-forget: don't block on the network teardown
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

      yield* controller.stream;

      finished = true;
    } finally {
      // Only clear our own hook: if the 5s cancel timeout fired, this
      // generator can finish after the next job registered its hook.
      if (identical(_stopNative, stopOnce)) {
        _stopNative = null;
      }

      // Only stop what is actually streaming; a failure in image prep has
      // nothing to stop.
      if (generating && !finished) {
        try {
          logger.info("Stopping once...");
          await stopOnce().timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              logger.info("stopOnce() timed out!");
            },
          );
          logger.info("Stopped once");
        } catch (_) {}
      }
    }
  }
}
