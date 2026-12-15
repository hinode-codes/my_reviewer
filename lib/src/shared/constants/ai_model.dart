const String hfToken = String.fromEnvironment('HF_TOKEN');

const String qwenCommitHash = '52d6c8ffea26cc873ac5ad116f8631268d7eb503';
const String qwenRepoBase =
    'https://huggingface.co/Qwen/Qwen3-VL-2B-Instruct-GGUF/resolve/$qwenCommitHash';

const String adapterCommitHash = '9480bb73058359f28eac453394d74e3e38712dda';
const String adapterRepoBase =
    'https://huggingface.co/hinode-codes/qwen_adapter_handwriting/resolve/$adapterCommitHash';

const String baseModelUrl = "$qwenRepoBase/Qwen3VL-2B-Instruct-Q4_K_M.gguf";
const String adapterModelUrl = "$adapterRepoBase/adapter.gguf";
const String adapterModelFileName = 'adapter.gguf';
const String baseModelFileName = 'Qwen3VL-2B-Instruct-Q4_K_M.gguf';
const String modelsDir = 'models';
const String baseModelRelativePath =
    '$modelsDir/$baseModelFileName'; // 'models/Qwen3VL-2B-Instruct-Q4_K_M.gguf'
const String adapterModelRelativePath = '$modelsDir/$adapterModelFileName';
const String mmprojFileName = "mmproj-Qwen3VL-2B-Instruct-Q8_0.gguf";
const String mmprojRelativePath = "$modelsDir/$mmprojFileName";
const String mmprojUrl = "$qwenRepoBase/mmproj-Qwen3VL-2B-Instruct-Q8_0.gguf";

// Read at compile time: flutter run --dart-define=AI_TOKEN=xxxx
// Compile-time, so it is also visible inside the foreground-task isolate.
const String aiToken = String.fromEnvironment('AI_TOKEN');
const String geminiOcrModel = 'gemini-3.5-flash-lite';

// Mirrors the old first-token timeout; unverified whether the package applies
// it to a whole stream or per request.
const Duration geminiRequestTimeout = Duration(minutes: 10);

// FlutterImageCompress outputs JPEG by default.
const String ocrImageMimeType = 'image/jpeg';
// In lib/src/shared/constants/ai_model.dart
const String geminiQuizModel = 'gemini-3.5-flash-lite';
