sealed class PageTranscriptionState {
  const PageTranscriptionState();
}

// No job data yet for this page (window just reached it).
final class PageTranscriptionLoading extends PageTranscriptionState {
  const PageTranscriptionLoading();
}

// The job lookup itself failed (not the transcription).
final class PageTranscriptionLoadFailed extends PageTranscriptionState {
  const PageTranscriptionLoadFailed({required this.error});

  final Object error;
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
}

// no failure yet, initial queue
final class PageTranscriptionQueued extends PageTranscriptionState {
  const PageTranscriptionQueued({
    required this.jobId,
    required this.queueNumber,
  });

  final String jobId;
  final int queueNumber;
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
}

final class PageTranscriptionSucceeded extends PageTranscriptionState {
  const PageTranscriptionSucceeded({
    required this.jobId,
    required this.markdown,
    required this.wordCount,
    required this.timeMsToTranscribe,
    required this.readingTimeMs,
  });

  final String jobId;
  final String markdown;
  final int wordCount;
  final int readingTimeMs;
  final int timeMsToTranscribe;
}
