sealed class PageTranscriptionState {
  const PageTranscriptionState();
}

// No job data yet for this page (window just reached it).
final class PageTranscriptionLoading extends PageTranscriptionState {
  const PageTranscriptionLoading();
  @override
  bool operator ==(Object other) => other is PageTranscriptionLoading;

  @override
  int get hashCode => runtimeType.hashCode;
}

// The job lookup itself failed (not the transcription).
final class PageTranscriptionLoadFailed extends PageTranscriptionState {
  const PageTranscriptionLoadFailed({required this.error});

  final Object error;
  @override
  bool operator ==(Object other) => other is PageTranscriptionLoadFailed;

  @override
  int get hashCode => runtimeType.hashCode;
}

// Loaded fine, but no job exists yet, so the UI can offer "Transcribe".
final class PageTranscriptionNone extends PageTranscriptionState {
  const PageTranscriptionNone();
}

// cancelled state but with values too
final class PageTranscriptionCancelled extends PageTranscriptionState {
  const PageTranscriptionCancelled({
    required this.jobId,
    required this.partialOutput,
    required this.elapsedMs,
  });

  final String jobId;
  final String partialOutput;
  final int elapsedMs;
  @override
  bool operator ==(Object other) =>
      other is PageTranscriptionCancelled &&
      other.jobId == jobId &&
      other.partialOutput == partialOutput &&
      other.elapsedMs == elapsedMs;

  @override
  int get hashCode => Object.hash(jobId, partialOutput, elapsedMs);
}

// no failure yet, initial queue
final class PageTranscriptionQueued extends PageTranscriptionState {
  const PageTranscriptionQueued({
    required this.jobId,
    required this.queueNumber,
  });

  final String jobId;
  final int queueNumber;

  @override
  bool operator ==(Object other) =>
      other is PageTranscriptionQueued &&
      other.jobId == jobId &&
      other.queueNumber == queueNumber;

  @override
  int get hashCode => Object.hash(jobId, queueNumber);
}

// if cancelled but then resumed, known by checking partialOutput
final class PageTranscriptionResumed extends PageTranscriptionState {
  const PageTranscriptionResumed({
    required this.jobId,
    required this.partialOutput,
    required this.elapsedMs,
  });

  final String jobId;
  final String partialOutput;
  final int elapsedMs;
  @override
  bool operator ==(Object other) =>
      other is PageTranscriptionResumed &&
      other.jobId == jobId &&
      other.partialOutput == partialOutput &&
      other.elapsedMs == elapsedMs;

  @override
  int get hashCode => Object.hash(jobId, partialOutput, elapsedMs);
}

// final failure, end state
final class PageTranscriptionDead extends PageTranscriptionState {
  const PageTranscriptionDead({
    required this.jobId,
    required this.errorMessage,
    required this.partialOutput,
  });

  final String jobId;
  final String errorMessage;
  final String partialOutput;
  @override
  bool operator ==(Object other) =>
      other is PageTranscriptionDead &&
      other.jobId == jobId &&
      other.errorMessage == errorMessage &&
      other.partialOutput == partialOutput;

  @override
  int get hashCode => Object.hash(jobId, errorMessage, partialOutput);
}

// the 'queued' when fail but can be retried (queued w/ lastError)
final class PageTranscriptionRetrying extends PageTranscriptionState {
  const PageTranscriptionRetrying({
    required this.jobId,
    required this.attempts,
    required this.maxAttempts,
    required this.errorMessage,
    required this.retryDelay,
    required this.queueNumber,
  });

  final String jobId;
  final int attempts;
  final int maxAttempts;
  final String errorMessage;
  final int retryDelay;
  final int queueNumber;
  // retryDelay is left out on purpose: the controller recomputes it from
  // DateTime.now() on every emission, so it would make every emission look
  // changed. The view only reads it when the countdown restarts, and that
  // restart is keyed on (jobId, attempts), which are compared here.
  @override
  bool operator ==(Object other) =>
      other is PageTranscriptionRetrying &&
      other.jobId == jobId &&
      other.attempts == attempts &&
      other.maxAttempts == maxAttempts &&
      other.errorMessage == errorMessage &&
      other.queueNumber == queueNumber;

  @override
  int get hashCode =>
      Object.hash(jobId, attempts, maxAttempts, errorMessage, queueNumber);
}

final class PageTranscriptionRunning extends PageTranscriptionState {
  const PageTranscriptionRunning({
    required this.jobId,
    required this.partialOutput,
    required this.wordCount,
    required this.elapsedMs,
  });

  final String jobId;
  final String partialOutput;
  final int wordCount;
  final int elapsedMs;
  @override
  bool operator ==(Object other) =>
      other is PageTranscriptionRunning &&
      other.jobId == jobId &&
      other.partialOutput == partialOutput &&
      other.wordCount == wordCount &&
      other.elapsedMs == elapsedMs;

  @override
  int get hashCode => Object.hash(jobId, partialOutput, wordCount, elapsedMs);
}

final class PageTranscriptionSucceeded extends PageTranscriptionState {
  const PageTranscriptionSucceeded({
    required this.jobId,
    required this.content,
    required this.wordCount,
    required this.timeMsToTranscribe,
    required this.readingTimeMs,
  });

  /// Null when the transcription exists but its job was deleted (for example
  /// from the jobs page). Such a page can still be read and corrected, but
  /// there is no job to requeue.
  final String? jobId;
  final String content;
  final int wordCount;
  final int readingTimeMs;
  final int timeMsToTranscribe;
  @override
  bool operator ==(Object other) =>
      other is PageTranscriptionSucceeded &&
      other.jobId == jobId &&
      other.content == content &&
      other.wordCount == wordCount &&
      other.readingTimeMs == readingTimeMs &&
      other.timeMsToTranscribe == timeMsToTranscribe;

  @override
  int get hashCode =>
      Object.hash(jobId, content, wordCount, readingTimeMs, timeMsToTranscribe);
}
