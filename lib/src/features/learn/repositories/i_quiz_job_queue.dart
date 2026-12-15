import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';

abstract interface class IQuizJobQueue {
  /// Queues [payload] as a quiz-generation job and makes sure the
  /// background worker is running to pick it up. Throws if it cannot.
  Future<void> enqueue(QuizGenerationJobPayload payload);
}