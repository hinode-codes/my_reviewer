import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_detail_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/flashcard_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/screens/deck_detail_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/deck_edit_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/flashcard_session_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/learn_main_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/question_bank_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/question_edit_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_session_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_stats_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/docs_main_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_edit_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/scan_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/docs_main_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/group_edit_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/group_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/page_image_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/page_transcription_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/page_viewer_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/scan_preview_screen.dart';
import 'package:my_reviewer/src/features/settings/controllers/jobs_controller.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/screens/jobs_screen.dart';
import 'package:my_reviewer/src/features/settings/screens/settings_screen.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:provider/provider.dart';

import 'main_page_screen.dart';

part "routes.g.dart";

final rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: "Root Navigator",
);

final pageViewerNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: "Page Viewer Navigator",
);

@TypedStatefulShellRoute<MainShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<DocsShellBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<DocsRouteData>(
          path: "/docs",
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<DocsScanPreviewRouteData>(path: "scan"),
            TypedGoRoute<DocsGroupRouteData>(
              path: "groups/:groupId",
              routes: <TypedRoute<RouteData>>[
                TypedGoRoute<DocsGroupEditRouteData>(path: "edit"),
                TypedShellRoute<PageViewerShellRouteData>(
                  routes: <TypedRoute<RouteData>>[
                    TypedGoRoute<DocsPageViewerRouteData>(path: ":docId"),
                    TypedGoRoute<DocsPageViewerTranscriptionRouteData>(
                      path: ":docId/transcription",
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<LearnShellBranchData>(
      routes: <TypedRoute<RouteData>>[
        // Under LearnShellBranchData -> LearnRouteData:
        TypedGoRoute<LearnRouteData>(
          path: "/learn",
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<LearnStatsRouteData>(path: "stats"),
            TypedGoRoute<LearnQuestionsRouteData>(
              path: "questions",
              routes: <TypedRoute<RouteData>>[
                TypedGoRoute<LearnQuestionCreateRouteData>(path: "new"),
                TypedGoRoute<LearnQuestionEditRouteData>(
                  path: ":questionId/edit",
                ),
              ],
            ),
            TypedGoRoute<LearnDeckRouteData>(
              path: "decks/:deckId",
              routes: <TypedRoute<RouteData>>[
                TypedGoRoute<LearnDeckEditRouteData>(path: "edit"),
                TypedGoRoute<LearnDeckQuizRouteData>(path: "quiz"),
                TypedGoRoute<LearnDeckFlashcardsRouteData>(path: "flashcards"),
              ],
            ),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<SettingsShellBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsRouteData>(
          path: "/settings",
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<SettingsJobsRouteData>(path: "jobs"),
          ],
        ),
      ],
    ),
  ],
)
class MainShellRouteData extends StatefulShellRouteData {
  const MainShellRouteData();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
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
      child: MainPageScreen(navigationShell: navigationShell),
    );
  }
}

class DocsShellBranchData extends StatefulShellBranchData {
  const DocsShellBranchData();

  static final $observers = <NavigatorObserver>[];
}

class DocsRouteData extends GoRouteData with $DocsRouteData {
  const DocsRouteData({this.query});

  final String? query;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<DocsMainController>(
      create: (_) => getIt<DocsMainController>(),
      child: DocsMainScreen(query: query),
    );
  }
}

class DocsScanPreviewRouteData extends GoRouteData
    with $DocsScanPreviewRouteData {
  const DocsScanPreviewRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<ScanController>(
      create: (_) => getIt<ScanController>(),
      child: const ScanPreviewScreen(),
    );
  }
}

class DocsGroupRouteData extends GoRouteData with $DocsGroupRouteData {
  const DocsGroupRouteData({required this.groupId, this.$extra});

  final String groupId;
  final List<ScannedDocumentModel>? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<GroupController>(
      create: (_) => getIt<GroupController>(
        param1: (groupId: groupId, initialDocuments: $extra),
      ),
      child: const GroupScreen(),
    );
  }
}

class DocsGroupEditRouteData extends GoRouteData with $DocsGroupEditRouteData {
  const DocsGroupEditRouteData({required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<GroupEditController>(
      create: (_) {
        final controller = getIt<GroupEditController>(param1: groupId);

        unawaited(controller.initialize());

        return controller;
      },
      child: const GroupEditScreen(),
    );
  }
}

class PageViewerShellRouteData extends ShellRouteData {
  const PageViewerShellRouteData();

  static final GlobalKey<NavigatorState> $navigatorKey = pageViewerNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final groupId = state.pathParameters['groupId']!;
    final docId = state.pathParameters['docId']!;
    final extra = state.extra;
    final initialDocuments = extra is List<ScannedDocumentModel> ? extra : null;

    return ChangeNotifierProvider<PageViewerController>(
      create: (_) {
        final controller = getIt<PageViewerController>(
          param1: (
            groupId: groupId,
            docId: docId,
            loadedDocuments: initialDocuments,
          ),
        );

        unawaited(controller.initialize());

        return controller;
      },
      child: PageViewerScreen(navigator: navigator),
    );
  }
}

class DocsPageViewerRouteData extends GoRouteData
    with $DocsPageViewerRouteData {
  DocsPageViewerRouteData({
    required this.groupId,
    required this.docId,
    this.$extra,
  });

  final String groupId;
  final String docId;
  List<ScannedDocumentModel>? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const DocsPageImageScreen();
  }
}

class DocsPageViewerTranscriptionRouteData extends GoRouteData
    with $DocsPageViewerTranscriptionRouteData {
  DocsPageViewerTranscriptionRouteData({
    required this.groupId,
    required this.docId,
    this.$extra,
  });

  final String groupId;
  final String docId;
  List<ScannedDocumentModel>? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProxyProvider<
      PageViewerController,
      PageViewerTranscriptionController
    >(
      create: (_) =>
          getIt<PageViewerTranscriptionController>()
            ..updateViewer(context.read<PageViewerController>()),
      update: (context, viewer, transcription) {
        return transcription!..updateViewer(viewer);
      },
      child: const PageTranscriptionScreen(),
    );
  }
}

class LearnShellBranchData extends StatefulShellBranchData {
  const LearnShellBranchData();

  static final $observers = <NavigatorObserver>[];
}

class LearnRouteData extends GoRouteData with $LearnRouteData {
  const LearnRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<LearnMainController>(
      create: (_) => getIt<LearnMainController>(),
      child: LearnMainScreen(
        onOpenDeck: (QuizDeck deck) {
          LearnDeckRouteData(deckId: deck.id, $extra: deck).go(context);
        },
      ),
    );
  }
}

class LearnStatsRouteData extends GoRouteData with $LearnStatsRouteData {
  const LearnStatsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizStatsController>(
      create: (_) => getIt<QuizStatsController>(),
      child: QuizStatsScreen(
        onSelectDeck: (String deckId) {
          // Wired to LearnDeckStatsRouteData(deckId: deckId).go(context) in Step 2
        },
      ),
    );
  }
}

class LearnQuestionsRouteData extends GoRouteData
    with $LearnQuestionsRouteData {
  const LearnQuestionsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuestionBankController>(
      create: (_) {
        final controller = getIt<QuestionBankController>();
        unawaited(controller.initialize());
        return controller;
      },
      child: const QuestionBankScreen(),
    );
  }
}

class LearnQuestionCreateRouteData extends GoRouteData
    with $LearnQuestionCreateRouteData {
  const LearnQuestionCreateRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuestionEditController>(
      create: (_) {
        final controller = getIt<QuestionEditController>(param1: null);
        unawaited(controller.initialize());
        return controller;
      },
      child: const QuestionEditScreen(),
    );
  }
}

class LearnQuestionEditRouteData extends GoRouteData
    with $LearnQuestionEditRouteData {
  const LearnQuestionEditRouteData({required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuestionEditController>(
      create: (_) {
        final controller = getIt<QuestionEditController>(param1: questionId);
        unawaited(controller.initialize());
        return controller;
      },
      child: const QuestionEditScreen(),
    );
  }
}

class LearnDeckRouteData extends GoRouteData with $LearnDeckRouteData {
  const LearnDeckRouteData({required this.deckId, this.$extra});

  final String deckId;
  final QuizDeck? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<DeckDetailController>(
      create: (_) => getIt<DeckDetailController>(
        param1: DeckDetailArgs(deckId: deckId, initialDeck: $extra),
      ),
      child: DeckDetailScreen(
        onStartQuiz: () => LearnDeckQuizRouteData(deckId: deckId).go(context),
        onStartFlashcards: () =>
            LearnDeckFlashcardsRouteData(deckId: deckId).go(context),
      ),
    );
  }
}

class LearnDeckEditRouteData extends GoRouteData with $LearnDeckEditRouteData {
  const LearnDeckEditRouteData({required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<DeckEditController>(
      create: (_) {
        final controller = getIt<DeckEditController>(param1: deckId);
        unawaited(controller.initialize());
        return controller;
      },
      child: const DeckEditScreen(),
    );
  }
}

class LearnDeckQuizRouteData extends GoRouteData with $LearnDeckQuizRouteData {
  const LearnDeckQuizRouteData({required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizSessionController>(
      create: (_) {
        final controller = getIt<QuizSessionController>(param1: deckId);
        unawaited(controller.initialize());
        return controller;
      },
      child: QuizSessionScreen(deckId: deckId),
    );
  }
}

class LearnDeckFlashcardsRouteData extends GoRouteData
    with $LearnDeckFlashcardsRouteData {
  const LearnDeckFlashcardsRouteData({required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<FlashcardSessionController>(
      create: (_) {
        final controller = getIt<FlashcardSessionController>(param1: deckId);
        unawaited(controller.initialize());
        return controller;
      },
      child: FlashcardSessionScreen(deckId: deckId),
    );
  }
}

class SettingsShellBranchData extends StatefulShellBranchData {
  const SettingsShellBranchData();
}

class SettingsRouteData extends GoRouteData with $SettingsRouteData {
  const SettingsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const SettingsScreen();
  }
}

class SettingsJobsRouteData extends GoRouteData with $SettingsJobsRouteData {
  const SettingsJobsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<JobsController>(
      create: (_) => getIt<JobsController>(),
      child: const JobsScreen(),
    );
  }
}
