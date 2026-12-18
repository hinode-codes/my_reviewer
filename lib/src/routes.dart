import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/attempt_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_detail_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/flashcard_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_bank_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/question_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_creation_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_document_source_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_existing_questions_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_generation_config_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_json_import_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_notes_source_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_quick_scan_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_method.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_target.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/screens/attempt_stats_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/deck_detail_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/deck_edit_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/deck_stats_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/flashcard_session_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/learn_main_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/question_bank_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/question_edit_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_documents_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_existing_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_generate_options_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_import_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_methods_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_name_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_notes_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_create_quick_scan_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_session_screen.dart';
import 'package:my_reviewer/src/features/learn/screens/quiz_stats_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/docs_main_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/group_edit_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/scan_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/add_group_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/create_group_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/docs_main_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/group_edit_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/group_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/page_details_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/page_image_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/page_transcription_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/page_viewer_screen.dart';
import 'package:my_reviewer/src/features/scanned_documents/screens/scan_preview_screen.dart';
import 'package:my_reviewer/src/features/settings/controllers/jobs_controller.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/screens/jobs_screen.dart';
import 'package:my_reviewer/src/features/settings/screens/settings_screen.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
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
            TypedGoRoute<DocsAddGroupRouteData>(
              path: "add",
              routes: <TypedRoute<RouteData>>[
                TypedGoRoute<DocsCreateGroupRouteData>(path: "create"),
              ],
            ),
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
                    TypedGoRoute<DocsPageViewerDetailsRouteData>(
                      path: ":docId/details",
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
            TypedGoRoute<LearnStatsRouteData>(
              path: "stats",
              routes: <TypedRoute<RouteData>>[
                TypedGoRoute<LearnDeckStatsRouteData>(
                  path: "decks/:deckId",
                  routes: <TypedRoute<RouteData>>[
                    TypedGoRoute<LearnAttemptStatsRouteData>(
                      path: "attempts/:attemptId",
                    ),
                  ],
                ),
              ],
            ),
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
                TypedGoRoute<LearnDeckQuizRouteData>(
                  path: "quiz",
                  routes: <TypedRoute<RouteData>>[
                    TypedGoRoute<LearnDeckQuizAttemptStatsRouteData>(
                      path: "attempts/:attemptId",
                    ),
                  ],
                ),
                TypedGoRoute<LearnDeckFlashcardsRouteData>(path: "flashcards"),
              ],
            ),
            // Add-deck flow. The shell holds the deck name for all its screens.
            TypedShellRoute<LearnCreateShellRouteData>(
              routes: <TypedRoute<RouteData>>[
                TypedGoRoute<LearnCreateNameRouteData>(
                  path: "create/:target/name",
                ),
                TypedGoRoute<LearnCreateMethodsRouteData>(
                  path: "create/:target",
                ),
                TypedGoRoute<LearnCreateQuickScanRouteData>(
                  path: "create/:target/scan",
                ),
                TypedGoRoute<LearnCreateDocumentsRouteData>(
                  path: "create/:target/documents",
                ),
                TypedGoRoute<LearnCreateNotesRouteData>(
                  path: "create/:target/notes",
                ),
                TypedGoRoute<LearnCreateGenerateOptionsRouteData>(
                  path: "create/:target/generate",
                ),
                TypedGoRoute<LearnCreateImportRouteData>(
                  path: "create/:target/import",
                ),
                TypedGoRoute<LearnCreateExistingRouteData>(
                  path: "create/:target/existing",
                ),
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
    return MainPageScreen(navigationShell: navigationShell);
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

class DocsAddGroupRouteData extends GoRouteData with $DocsAddGroupRouteData {
  const DocsAddGroupRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AddGroupScreen(
      onSelect: (AddGroupMethod method) {
        switch (method) {
          case AddGroupMethod.scan:
            unawaited(const DocsScanPreviewRouteData().push<void>(context));
          case AddGroupMethod.create:
            unawaited(const DocsCreateGroupRouteData().push<void>(context));
        }
      },
    );
  }
}

class DocsCreateGroupRouteData extends GoRouteData
    with $DocsCreateGroupRouteData {
  const DocsCreateGroupRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return CreateGroupScreen(
      onCreated: (String groupId) {
        DocsGroupRouteData(groupId: groupId, $extra: const []).go(context);
      },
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

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final groupId = state.pathParameters['groupId']!;
    final docId = state.pathParameters['docId']!;
    final extra = state.extra;
    final initialDocuments = extra is List<ScannedDocumentModel> ? extra : null;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<PageViewerController>(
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
        ),
        // Lifted to the shell so image, transcription, and details routes
        // share one controller without re-subscribing on switch.
        ChangeNotifierProxyProvider<
          PageViewerController,
          PageViewerTranscriptionController
        >(
          create: (context) =>
              getIt<PageViewerTranscriptionController>()
                ..updateViewer(context.read<PageViewerController>()),
          update: (_, viewer, transcription) =>
              transcription!..updateViewer(viewer),
        ),
      ],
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
    return const PageTranscriptionScreen();
  }
}

class DocsPageViewerDetailsRouteData extends GoRouteData
    with $DocsPageViewerDetailsRouteData {
  DocsPageViewerDetailsRouteData({
    required this.groupId,
    required this.docId,
    this.$extra,
  });

  final String groupId;
  final String docId;
  List<ScannedDocumentModel>? $extra;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return CustomTransitionPage<void>(
      key: state.pageKey,
      opaque: false,
      transitionDuration: reduceMotion ? Duration.zero : AnimationConstants.md,
      reverseTransitionDuration: reduceMotion
          ? Duration.zero
          : AnimationConstants.md,
      child: const PageDetailsScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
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

Widget _buildAttemptStats(String attemptId, {bool allowDelete = true}) {
  return ChangeNotifierProvider<AttemptStatsController>(
    create: (_) => getIt<AttemptStatsController>(param1: attemptId),
    child: AttemptStatsScreen(allowDelete: allowDelete),
  );
}

class LearnStatsRouteData extends GoRouteData with $LearnStatsRouteData {
  const LearnStatsRouteData();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizStatsController>(
      create: (_) => getIt<QuizStatsController>(),
      child: QuizStatsScreen(
        onSelectDeck: (String deckId) {
          LearnDeckStatsRouteData(deckId: deckId).push(context);
        },
      ),
    );
  }
}

class LearnDeckStatsRouteData extends GoRouteData
    with $LearnDeckStatsRouteData {
  const LearnDeckStatsRouteData({required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<DeckStatsController>(
      create: (_) => getIt<DeckStatsController>(param1: deckId),
      child: DeckStatsScreen(
        onSelectAttempt: (String attemptId) {
          LearnAttemptStatsRouteData(
            deckId: deckId,
            attemptId: attemptId,
          ).push(context);
        },
      ),
    );
  }
}

class LearnAttemptStatsRouteData extends GoRouteData
    with $LearnAttemptStatsRouteData {
  const LearnAttemptStatsRouteData({
    required this.deckId,
    required this.attemptId,
  });

  final String deckId;
  final String attemptId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      _buildAttemptStats(attemptId);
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

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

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

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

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

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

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

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizSessionController>(
      create: (_) {
        final controller = getIt<QuizSessionController>(param1: deckId);
        unawaited(controller.initialize());
        return controller;
      },
      child: QuizSessionScreen(
        deckId: deckId,
        onSeeStats: (String attemptId) {
          LearnDeckQuizAttemptStatsRouteData(
            deckId: deckId,
            attemptId: attemptId,
          ).go(context);
        },
      ),
    );
  }
}

class LearnDeckQuizAttemptStatsRouteData extends GoRouteData
    with $LearnDeckQuizAttemptStatsRouteData {
  const LearnDeckQuizAttemptStatsRouteData({
    required this.deckId,
    required this.attemptId,
  });

  final String deckId;
  final String attemptId;

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      _buildAttemptStats(attemptId, allowDelete: false);
}

class LearnDeckFlashcardsRouteData extends GoRouteData
    with $LearnDeckFlashcardsRouteData {
  const LearnDeckFlashcardsRouteData({required this.deckId});

  final String deckId;

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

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

/// Leaves the create flow: back to the Learn tab, then shows [message].
/// The messenger is captured first because `go` disposes the flow's context.
void _finishQuizCreate(BuildContext context, String target, String message) {
  final messenger = ScaffoldMessenger.of(context);
  final deckId = quizCreateTargetToDeckId(target);
  if (deckId != null) {
    LearnDeckRouteData(deckId: deckId).go(context);
  } else {
    const LearnRouteData().go(context);
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

/// Holds the deck name (or append target) for every screen of the create flow.
/// Created once when the flow opens and disposed when it is left, so going
/// back never loses the name.
class LearnCreateShellRouteData extends ShellRouteData {
  const LearnCreateShellRouteData();

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final target = state.pathParameters['target']!;

    return ChangeNotifierProvider<QuizCreationSessionController>(
      create: (_) => getIt<QuizCreationSessionController>(
        param1: quizCreateTargetToDeckId(target),
      ),
      child: navigator,
    );
  }
}

class LearnCreateNameRouteData extends GoRouteData
    with $LearnCreateNameRouteData {
  const LearnCreateNameRouteData({required this.target});

  final String target;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return QuizCreateNameScreen(
      onContinue: () => unawaited(
        LearnCreateMethodsRouteData(target: target).push<void>(context),
      ),
    );
  }
}

class LearnCreateMethodsRouteData extends GoRouteData
    with $LearnCreateMethodsRouteData {
  const LearnCreateMethodsRouteData({required this.target});

  final String target;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return QuizCreateMethodsScreen(
      onSelect: (QuizCreateMethod method) {
        final route = switch (method) {
          QuizCreateMethod.scanAndGenerate => LearnCreateQuickScanRouteData(
            target: target,
          ),
          QuizCreateMethod.generateFromDocuments =>
            LearnCreateDocumentsRouteData(target: target),
          QuizCreateMethod.generateFromNotes => LearnCreateNotesRouteData(
            target: target,
          ),
          QuizCreateMethod.importJson => LearnCreateImportRouteData(
            target: target,
          ),
          QuizCreateMethod.selectExisting => LearnCreateExistingRouteData(
            target: target,
          ),
        };
        unawaited(route.push<void>(context));
      },
    );
  }
}

class LearnCreateQuickScanRouteData extends GoRouteData
    with $LearnCreateQuickScanRouteData {
  const LearnCreateQuickScanRouteData({required this.target});

  final String target;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizQuickScanController>(
      create: (_) => getIt<QuizQuickScanController>(
        param1: quizCreateTargetToDeckId(target),
      ),
      child: QuizCreateQuickScanScreen(
        onContinue: (QuizGenerationSource source) => unawaited(
          LearnCreateGenerateOptionsRouteData(
            target: target,
            $extra: source,
          ).push<void>(context),
        ),
      ),
    );
  }
}

class LearnCreateDocumentsRouteData extends GoRouteData
    with $LearnCreateDocumentsRouteData {
  const LearnCreateDocumentsRouteData({required this.target});

  final String target;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizDocumentSourceController>(
      create: (_) => getIt<QuizDocumentSourceController>(
        param1: quizCreateTargetToDeckId(target),
      ),
      child: QuizCreateDocumentsScreen(
        onContinue: (QuizGenerationSource source) => unawaited(
          LearnCreateGenerateOptionsRouteData(
            target: target,
            $extra: source,
          ).push<void>(context),
        ),
      ),
    );
  }
}

class LearnCreateNotesRouteData extends GoRouteData
    with $LearnCreateNotesRouteData {
  const LearnCreateNotesRouteData({required this.target});

  final String target;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizNotesSourceController>(
      create: (_) => getIt<QuizNotesSourceController>(
        param1: quizCreateTargetToDeckId(target),
      ),
      child: QuizCreateNotesScreen(
        onContinue: (QuizGenerationSource source) => unawaited(
          LearnCreateGenerateOptionsRouteData(
            target: target,
            $extra: source,
          ).push<void>(context),
        ),
      ),
    );
  }
}

class LearnCreateGenerateOptionsRouteData extends GoRouteData
    with $LearnCreateGenerateOptionsRouteData {
  const LearnCreateGenerateOptionsRouteData({
    required this.target,
    this.$extra,
  });

  final String target;
  final QuizGenerationSource? $extra;

  /// The source travels as `$extra`, which is lost if the process is restored.
  /// Without it there is nothing to generate from, so go back to the methods.
  @override
  String? redirect(BuildContext context, GoRouterState state) => $extra == null
      ? LearnCreateMethodsRouteData(target: target).location
      : null;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    // Read before the provider builds. The provider creates the controller
    // and disposes it with this route; disposing it from outside ran while
    // the exit animation still drew a focused TextField and tripped the
    // `_dependents.isEmpty` assertion (see the old GenerateQuizFlow).
    final questionCount = context.read<SettingsController>().quizQuestionCount;
    final deckName = context.read<QuizCreationSessionController>().deckName;

    return ChangeNotifierProvider<QuizGenerationConfigController>(
      create: (_) => QuizGenerationConfigController(
        source: $extra!,
        questionCount: questionCount,
        deckName: deckName,
      ),
      child: QuizCreateGenerateOptionsScreen(
        onQueued: () =>
            _finishQuizCreate(context, target, t.learn.generate.queued),
      ),
    );
  }
}

class LearnCreateImportRouteData extends GoRouteData
    with $LearnCreateImportRouteData {
  const LearnCreateImportRouteData({required this.target});

  final String target;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizJsonImportController>(
      create: (_) => getIt<QuizJsonImportController>(
        param1: quizCreateTargetToDeckId(target),
      ),
      child: QuizCreateImportScreen(
        onFinished: (String message) =>
            _finishQuizCreate(context, target, message),
      ),
    );
  }
}

class LearnCreateExistingRouteData extends GoRouteData
    with $LearnCreateExistingRouteData {
  const LearnCreateExistingRouteData({required this.target});

  final String target;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChangeNotifierProvider<QuizExistingQuestionsController>(
      create: (_) => getIt<QuizExistingQuestionsController>(
        param1: quizCreateTargetToDeckId(target),
      ),
      child: QuizCreateExistingScreen(
        onFinished: (String message) =>
            _finishQuizCreate(context, target, message),
      ),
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
