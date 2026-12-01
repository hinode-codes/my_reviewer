import 'dart:async';

import 'package:background_downloader/background_downloader.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

const String hfToken = String.fromEnvironment('HF_TOKEN');

const String _qwenCommitHash = '52d6c8ffea26cc873ac5ad116f8631268d7eb503';
const String _qwenRepoBase =
    'https://huggingface.co/Qwen/Qwen3-VL-2B-Instruct-GGUF/resolve/$_qwenCommitHash';

const String _adapterCommitHash = '9480bb73058359f28eac453394d74e3e38712dda';
const String _adapterRepoBase =
    'https://huggingface.co/hinode-codes/qwen_adapter_handwriting/resolve/$_adapterCommitHash';

const String baseModelUrl = "$_qwenRepoBase/Qwen3VL-2B-Instruct-Q4_K_M.gguf";
const String adapterModelUrl = "$_adapterRepoBase/adapter.gguf";
const String adapterModelFileName = 'adapter.gguf';
const String baseModelFileName = 'Qwen3VL-2B-Instruct-Q4_K_M.gguf';
const String modelsDir = 'models';
const String baseModelRelativePath =
    '$modelsDir/$baseModelFileName'; // 'models/Qwen3VL-2B-Instruct-Q4_K_M.gguf'
const String adapterModelRelativePath = '$modelsDir/$adapterModelFileName';
const String mmprojFileName = "mmproj-Qwen3VL-2B-Instruct-Q8_0.gguf";
const String mmprojRelativePath = "$modelsDir/$mmprojFileName";
const String mmprojUrl = "$_qwenRepoBase/mmproj-Qwen3VL-2B-Instruct-Q8_0.gguf";

Future<void> main() async {
  await setupLocator();

  runApp(TranslationProvider(child: const MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router = GoRouter(
    navigatorKey: rootNavigatorKey,
    debugLogDiagnostics: true,
    initialLocation: DocsRouteData().location,
    routes: $appRoutes,
  );

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initModelDownloads());
    });
  }

  Future<void> _initModelDownloads() async {
    final status = await FileDownloader().permissions.status(
      PermissionType.notifications,
    );

    if (status != PermissionStatus.granted) {
      await FileDownloader().permissions.request(PermissionType.notifications);
    }

    const modelGroup = 'qwen_models';

    FileDownloader().configureNotificationForGroup(
      modelGroup,
      // Notifications for default group downloads
      running: const TaskNotification(
        'Download {filename}',
        'File: {filename} - {progress} - speed {networkSpeed} and {timeRemaining} remaining',
      ),
      complete: const TaskNotification(
        '{displayName} download {filename}',
        'Download complete',
      ),
      error: const TaskNotification('Download {filename}', 'Download failed'),
      paused: const TaskNotification(
        'Download {filename}',
        'Paused with metadata {metadata}',
      ),
      canceled: const TaskNotification('Download {filename}', 'Canceled'),
      progressBar: true,
    );

    // 1. Start downloader & reschedule tasks killed by the OS
    await FileDownloader().start(
      doRescheduleKilledTasks: true,
      autoCleanDatabase:
          false, // Keep completed records so startOrGetAll knows they finished
    );

    // 2. Rehydrate existing handles from the database first
    await FileDownloader().transfers.rehydrateFromDatabase(group: modelGroup);

    // 3. Define deterministic tasks (fixed taskIds prevent duplicate downloads)
    final headers = hfToken.isNotEmpty
        ? {'Authorization': 'Bearer $hfToken'}
        : <String, String>{};

    final tasks = [
      DownloadTask(
        taskId: 'qwen3_vl_2b_base_$_qwenCommitHash',
        url: baseModelUrl,
        filename: baseModelFileName,
        directory: modelsDir,
        baseDirectory: BaseDirectory.applicationSupport,
        group: modelGroup,
        headers: headers,
        allowPause: true, // Required for partial resume on Android/iOS
        transferHints: {TransferHint.largeFile},
        requiresWiFi: true,
      ),
      DownloadTask(
        taskId: 'qwen3_vl_adapter_$_adapterCommitHash',
        url: adapterModelUrl,
        filename: adapterModelFileName,
        directory: modelsDir,
        baseDirectory: BaseDirectory.applicationSupport,
        group: modelGroup,
        headers: headers,
        allowPause: true,
        transferHints: {TransferHint.largeFile},
        requiresWiFi: true,
      ),
      DownloadTask(
        taskId: 'qwen3_vl_2b_mmproj_$_qwenCommitHash',
        url: mmprojUrl,
        filename: mmprojFileName,
        directory: modelsDir,
        baseDirectory: BaseDirectory.applicationSupport,
        group: modelGroup,
        headers: headers,
        allowPause: true,
        transferHints: {TransferHint.largeFile},
        requiresWiFi: true,
      ),
    ];

    // 4. Start missing tasks OR re-attach to existing ones as a group
    final transfers = await FileDownloader().transfers.startOrGetAll(
      tasks,
      reEnqueueIfFailed: true,
      onProgress: (succeeded, failed) {
        debugPrint(
          'Model batch: $succeeded/${tasks.length} done ($failed failed)',
        );
      },
    );

    // 5. Explicitly resume any transfer that was left in a paused state
    for (final transfer in transfers) {
      if (transfer.status == TaskStatus.paused) {
        await transfer.resume();
      }
    }
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: t.common.title,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      routerConfig: _router,
    );
  }
}
