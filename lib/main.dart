import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';
import 'package:my_reviewer/src/shared/services/sound/i_sound_service.dart';
import 'package:my_reviewer/src/shared/utils/log.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  await setupLocator();

  debugWatchFrames();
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
      unawaited(_postStartupTasks());
    });
  }

  Future<void> _postStartupTasks() async {
    unawaited(getIt.getAsync<ISoundService>());
    final jobReadRepo = getIt<IJobReadRepository>();

    if (await jobReadRepo.countQueued() == 0) {
      return;
    }

    if ((await getIt.getAsync<AppSettingsService>()).effectiveAiToken.isEmpty) {
      return;
    }

    await getIt<ForegroundTaskCommander>().startWithPermission(
      ForegroundTaskType.ocr,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsController>(
          create: (_) {
            final settings = getIt<SettingsController>();
            unawaited(settings.initialize());
            return settings;
          },
        ),
        ChangeNotifierProvider<FullScreenController>(
          create: (_) => FullScreenController(),
        ),
      ],
      child: MaterialApp.router(
        title: t.common.title,
        locale: TranslationProvider.of(context).flutterLocale,
        supportedLocales: AppLocaleUtils.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.green,
          navigationBarTheme: NavigationBarThemeData(
            labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
            height: 56,
          ),
        ),
        routerConfig: _router,
        builder: (context, child) {
          // ignore: deprecated_member_use
          return MaterialUiCompatibilityBridge(child: child!);
        },
      ),
    );
  }
}
