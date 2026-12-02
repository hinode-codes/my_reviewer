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
