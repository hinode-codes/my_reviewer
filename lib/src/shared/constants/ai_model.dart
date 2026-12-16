// Read at compile time: flutter run --dart-define=AI_TOKEN=xxxx
// Compile-time, so it is also visible inside the foreground-task isolate.
const String aiToken = String.fromEnvironment('AI_TOKEN');

const String geminiOcrModel = 'gemini-3.5-flash-lite';
const String geminiQuizModel = 'gemini-3.5-flash-lite';

const List<String> availableGeminiModels = [geminiOcrModel];

// Mirrors the old first-token timeout; unverified whether the package applies
// it to a whole stream or per request.
const Duration geminiRequestTimeout = Duration(minutes: 10);

// FlutterImageCompress outputs JPEG by default.
const String ocrImageMimeType = 'image/jpeg';
