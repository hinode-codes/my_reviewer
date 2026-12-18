// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$mainShellRouteData];

RouteBase get $mainShellRouteData => StatefulShellRouteData.$route(
  factory: $MainShellRouteDataExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      observers: DocsShellBranchData.$observers,
      routes: [
        GoRouteData.$route(
          path: '/docs',
          hasOverriddenOnExit: false,
          factory: $DocsRouteData._fromState,
          routes: [
            GoRouteData.$route(
              path: 'add',
              hasOverriddenOnExit: false,
              factory: $DocsAddGroupRouteData._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'create',
                  hasOverriddenOnExit: false,
                  factory: $DocsCreateGroupRouteData._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'scan',
              hasOverriddenOnExit: false,
              factory: $DocsScanPreviewRouteData._fromState,
            ),
            GoRouteData.$route(
              path: 'groups/:groupId',
              hasOverriddenOnExit: false,
              factory: $DocsGroupRouteData._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'edit',
                  hasOverriddenOnExit: false,
                  factory: $DocsGroupEditRouteData._fromState,
                ),
                ShellRouteData.$route(
                  parentNavigatorKey:
                      PageViewerShellRouteData.$parentNavigatorKey,
                  factory: $PageViewerShellRouteDataExtension._fromState,
                  routes: [
                    GoRouteData.$route(
                      path: ':docId',
                      hasOverriddenOnExit: false,
                      factory: $DocsPageViewerRouteData._fromState,
                    ),
                    GoRouteData.$route(
                      path: ':docId/transcription',
                      hasOverriddenOnExit: false,
                      factory: $DocsPageViewerTranscriptionRouteData._fromState,
                    ),
                    GoRouteData.$route(
                      path: ':docId/details',
                      hasOverriddenOnExit: false,
                      factory: $DocsPageViewerDetailsRouteData._fromState,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      observers: LearnShellBranchData.$observers,
      routes: [
        GoRouteData.$route(
          path: '/learn',
          hasOverriddenOnExit: false,
          factory: $LearnRouteData._fromState,
          routes: [
            GoRouteData.$route(
              path: 'stats',
              hasOverriddenOnExit: false,
              factory: $LearnStatsRouteData._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'decks/:deckId',
                  hasOverriddenOnExit: false,
                  factory: $LearnDeckStatsRouteData._fromState,
                  routes: [
                    GoRouteData.$route(
                      path: 'attempts/:attemptId',
                      hasOverriddenOnExit: false,
                      factory: $LearnAttemptStatsRouteData._fromState,
                    ),
                  ],
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'questions',
              hasOverriddenOnExit: false,
              factory: $LearnQuestionsRouteData._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'new',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey:
                      LearnQuestionCreateRouteData.$parentNavigatorKey,
                  factory: $LearnQuestionCreateRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: ':questionId/edit',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey:
                      LearnQuestionEditRouteData.$parentNavigatorKey,
                  factory: $LearnQuestionEditRouteData._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'decks/:deckId',
              hasOverriddenOnExit: false,
              factory: $LearnDeckRouteData._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'edit',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey:
                      LearnDeckEditRouteData.$parentNavigatorKey,
                  factory: $LearnDeckEditRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'quiz',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey:
                      LearnDeckQuizRouteData.$parentNavigatorKey,
                  factory: $LearnDeckQuizRouteData._fromState,
                  routes: [
                    GoRouteData.$route(
                      path: 'attempts/:attemptId',
                      hasOverriddenOnExit: false,
                      parentNavigatorKey: LearnDeckQuizAttemptStatsRouteData
                          .$parentNavigatorKey,
                      factory: $LearnDeckQuizAttemptStatsRouteData._fromState,
                    ),
                  ],
                ),
                GoRouteData.$route(
                  path: 'flashcards',
                  hasOverriddenOnExit: false,
                  parentNavigatorKey:
                      LearnDeckFlashcardsRouteData.$parentNavigatorKey,
                  factory: $LearnDeckFlashcardsRouteData._fromState,
                ),
              ],
            ),
            ShellRouteData.$route(
              parentNavigatorKey: LearnCreateShellRouteData.$parentNavigatorKey,
              factory: $LearnCreateShellRouteDataExtension._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'create/:target/name',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateNameRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'create/:target',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateMethodsRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'create/:target/scan',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateQuickScanRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'create/:target/documents',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateDocumentsRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'create/:target/notes',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateNotesRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'create/:target/generate',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateGenerateOptionsRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'create/:target/import',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateImportRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'create/:target/existing',
                  hasOverriddenOnExit: false,
                  factory: $LearnCreateExistingRouteData._fromState,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/settings',
          hasOverriddenOnExit: false,
          factory: $SettingsRouteData._fromState,
          routes: [
            GoRouteData.$route(
              path: 'jobs',
              hasOverriddenOnExit: false,
              factory: $SettingsJobsRouteData._fromState,
            ),
          ],
        ),
      ],
    ),
  ],
);

extension $MainShellRouteDataExtension on MainShellRouteData {
  static MainShellRouteData _fromState(GoRouterState state) =>
      const MainShellRouteData();
}

mixin $DocsRouteData on GoRouteData {
  static DocsRouteData _fromState(GoRouterState state) =>
      DocsRouteData(query: state.uri.queryParameters['query']);

  DocsRouteData get _self => this as DocsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/docs',
    queryParams: {if (_self.query != null) 'query': _self.query},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DocsAddGroupRouteData on GoRouteData {
  static DocsAddGroupRouteData _fromState(GoRouterState state) =>
      const DocsAddGroupRouteData();

  @override
  String get location => GoRouteData.$location('/docs/add');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DocsCreateGroupRouteData on GoRouteData {
  static DocsCreateGroupRouteData _fromState(GoRouterState state) =>
      const DocsCreateGroupRouteData();

  @override
  String get location => GoRouteData.$location('/docs/add/create');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DocsScanPreviewRouteData on GoRouteData {
  static DocsScanPreviewRouteData _fromState(GoRouterState state) =>
      const DocsScanPreviewRouteData();

  @override
  String get location => GoRouteData.$location('/docs/scan');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DocsGroupRouteData on GoRouteData {
  static DocsGroupRouteData _fromState(GoRouterState state) =>
      DocsGroupRouteData(
        groupId: state.pathParameters['groupId']!,
        $extra: state.extra as List<ScannedDocumentModel>?,
      );

  DocsGroupRouteData get _self => this as DocsGroupRouteData;

  @override
  String get location => GoRouteData.$location(
    '/docs/groups/${Uri.encodeComponent(_self.groupId)}',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $DocsGroupEditRouteData on GoRouteData {
  static DocsGroupEditRouteData _fromState(GoRouterState state) =>
      DocsGroupEditRouteData(groupId: state.pathParameters['groupId']!);

  DocsGroupEditRouteData get _self => this as DocsGroupEditRouteData;

  @override
  String get location => GoRouteData.$location(
    '/docs/groups/${Uri.encodeComponent(_self.groupId)}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

extension $PageViewerShellRouteDataExtension on PageViewerShellRouteData {
  static PageViewerShellRouteData _fromState(GoRouterState state) =>
      const PageViewerShellRouteData();
}

mixin $DocsPageViewerRouteData on GoRouteData {
  static DocsPageViewerRouteData _fromState(GoRouterState state) =>
      DocsPageViewerRouteData(
        groupId: state.pathParameters['groupId']!,
        docId: state.pathParameters['docId']!,
        $extra: state.extra as List<ScannedDocumentModel>?,
      );

  DocsPageViewerRouteData get _self => this as DocsPageViewerRouteData;

  @override
  String get location => GoRouteData.$location(
    '/docs/groups/${Uri.encodeComponent(_self.groupId)}/${Uri.encodeComponent(_self.docId)}',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $DocsPageViewerTranscriptionRouteData on GoRouteData {
  static DocsPageViewerTranscriptionRouteData _fromState(GoRouterState state) =>
      DocsPageViewerTranscriptionRouteData(
        groupId: state.pathParameters['groupId']!,
        docId: state.pathParameters['docId']!,
        $extra: state.extra as List<ScannedDocumentModel>?,
      );

  DocsPageViewerTranscriptionRouteData get _self =>
      this as DocsPageViewerTranscriptionRouteData;

  @override
  String get location => GoRouteData.$location(
    '/docs/groups/${Uri.encodeComponent(_self.groupId)}/${Uri.encodeComponent(_self.docId)}/transcription',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $DocsPageViewerDetailsRouteData on GoRouteData {
  static DocsPageViewerDetailsRouteData _fromState(GoRouterState state) =>
      DocsPageViewerDetailsRouteData(
        groupId: state.pathParameters['groupId']!,
        docId: state.pathParameters['docId']!,
        $extra: state.extra as List<ScannedDocumentModel>?,
      );

  DocsPageViewerDetailsRouteData get _self =>
      this as DocsPageViewerDetailsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/docs/groups/${Uri.encodeComponent(_self.groupId)}/${Uri.encodeComponent(_self.docId)}/details',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $LearnRouteData on GoRouteData {
  static LearnRouteData _fromState(GoRouterState state) =>
      const LearnRouteData();

  @override
  String get location => GoRouteData.$location('/learn');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnStatsRouteData on GoRouteData {
  static LearnStatsRouteData _fromState(GoRouterState state) =>
      const LearnStatsRouteData();

  @override
  String get location => GoRouteData.$location('/learn/stats');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnDeckStatsRouteData on GoRouteData {
  static LearnDeckStatsRouteData _fromState(GoRouterState state) =>
      LearnDeckStatsRouteData(deckId: state.pathParameters['deckId']!);

  LearnDeckStatsRouteData get _self => this as LearnDeckStatsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/stats/decks/${Uri.encodeComponent(_self.deckId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnAttemptStatsRouteData on GoRouteData {
  static LearnAttemptStatsRouteData _fromState(GoRouterState state) =>
      LearnAttemptStatsRouteData(
        deckId: state.pathParameters['deckId']!,
        attemptId: state.pathParameters['attemptId']!,
      );

  LearnAttemptStatsRouteData get _self => this as LearnAttemptStatsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/stats/decks/${Uri.encodeComponent(_self.deckId)}/attempts/${Uri.encodeComponent(_self.attemptId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnQuestionsRouteData on GoRouteData {
  static LearnQuestionsRouteData _fromState(GoRouterState state) =>
      const LearnQuestionsRouteData();

  @override
  String get location => GoRouteData.$location('/learn/questions');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnQuestionCreateRouteData on GoRouteData {
  static LearnQuestionCreateRouteData _fromState(GoRouterState state) =>
      const LearnQuestionCreateRouteData();

  @override
  String get location => GoRouteData.$location('/learn/questions/new');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnQuestionEditRouteData on GoRouteData {
  static LearnQuestionEditRouteData _fromState(GoRouterState state) =>
      LearnQuestionEditRouteData(
        questionId: state.pathParameters['questionId']!,
      );

  LearnQuestionEditRouteData get _self => this as LearnQuestionEditRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/questions/${Uri.encodeComponent(_self.questionId)}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnDeckRouteData on GoRouteData {
  static LearnDeckRouteData _fromState(GoRouterState state) =>
      LearnDeckRouteData(
        deckId: state.pathParameters['deckId']!,
        $extra: state.extra as QuizDeck?,
      );

  LearnDeckRouteData get _self => this as LearnDeckRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/decks/${Uri.encodeComponent(_self.deckId)}',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $LearnDeckEditRouteData on GoRouteData {
  static LearnDeckEditRouteData _fromState(GoRouterState state) =>
      LearnDeckEditRouteData(deckId: state.pathParameters['deckId']!);

  LearnDeckEditRouteData get _self => this as LearnDeckEditRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/decks/${Uri.encodeComponent(_self.deckId)}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnDeckQuizRouteData on GoRouteData {
  static LearnDeckQuizRouteData _fromState(GoRouterState state) =>
      LearnDeckQuizRouteData(deckId: state.pathParameters['deckId']!);

  LearnDeckQuizRouteData get _self => this as LearnDeckQuizRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/decks/${Uri.encodeComponent(_self.deckId)}/quiz',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnDeckQuizAttemptStatsRouteData on GoRouteData {
  static LearnDeckQuizAttemptStatsRouteData _fromState(GoRouterState state) =>
      LearnDeckQuizAttemptStatsRouteData(
        deckId: state.pathParameters['deckId']!,
        attemptId: state.pathParameters['attemptId']!,
      );

  LearnDeckQuizAttemptStatsRouteData get _self =>
      this as LearnDeckQuizAttemptStatsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/decks/${Uri.encodeComponent(_self.deckId)}/quiz/attempts/${Uri.encodeComponent(_self.attemptId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnDeckFlashcardsRouteData on GoRouteData {
  static LearnDeckFlashcardsRouteData _fromState(GoRouterState state) =>
      LearnDeckFlashcardsRouteData(deckId: state.pathParameters['deckId']!);

  LearnDeckFlashcardsRouteData get _self =>
      this as LearnDeckFlashcardsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/decks/${Uri.encodeComponent(_self.deckId)}/flashcards',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

extension $LearnCreateShellRouteDataExtension on LearnCreateShellRouteData {
  static LearnCreateShellRouteData _fromState(GoRouterState state) =>
      const LearnCreateShellRouteData();
}

mixin $LearnCreateNameRouteData on GoRouteData {
  static LearnCreateNameRouteData _fromState(GoRouterState state) =>
      LearnCreateNameRouteData(target: state.pathParameters['target']!);

  LearnCreateNameRouteData get _self => this as LearnCreateNameRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}/name',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnCreateMethodsRouteData on GoRouteData {
  static LearnCreateMethodsRouteData _fromState(GoRouterState state) =>
      LearnCreateMethodsRouteData(target: state.pathParameters['target']!);

  LearnCreateMethodsRouteData get _self => this as LearnCreateMethodsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnCreateQuickScanRouteData on GoRouteData {
  static LearnCreateQuickScanRouteData _fromState(GoRouterState state) =>
      LearnCreateQuickScanRouteData(target: state.pathParameters['target']!);

  LearnCreateQuickScanRouteData get _self =>
      this as LearnCreateQuickScanRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}/scan',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnCreateDocumentsRouteData on GoRouteData {
  static LearnCreateDocumentsRouteData _fromState(GoRouterState state) =>
      LearnCreateDocumentsRouteData(target: state.pathParameters['target']!);

  LearnCreateDocumentsRouteData get _self =>
      this as LearnCreateDocumentsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}/documents',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnCreateNotesRouteData on GoRouteData {
  static LearnCreateNotesRouteData _fromState(GoRouterState state) =>
      LearnCreateNotesRouteData(target: state.pathParameters['target']!);

  LearnCreateNotesRouteData get _self => this as LearnCreateNotesRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}/notes',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnCreateGenerateOptionsRouteData on GoRouteData {
  static LearnCreateGenerateOptionsRouteData _fromState(GoRouterState state) =>
      LearnCreateGenerateOptionsRouteData(
        target: state.pathParameters['target']!,
        $extra: state.extra as QuizGenerationSource?,
      );

  LearnCreateGenerateOptionsRouteData get _self =>
      this as LearnCreateGenerateOptionsRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}/generate',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $LearnCreateImportRouteData on GoRouteData {
  static LearnCreateImportRouteData _fromState(GoRouterState state) =>
      LearnCreateImportRouteData(target: state.pathParameters['target']!);

  LearnCreateImportRouteData get _self => this as LearnCreateImportRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}/import',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LearnCreateExistingRouteData on GoRouteData {
  static LearnCreateExistingRouteData _fromState(GoRouterState state) =>
      LearnCreateExistingRouteData(target: state.pathParameters['target']!);

  LearnCreateExistingRouteData get _self =>
      this as LearnCreateExistingRouteData;

  @override
  String get location => GoRouteData.$location(
    '/learn/create/${Uri.encodeComponent(_self.target)}/existing',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRouteData on GoRouteData {
  static SettingsRouteData _fromState(GoRouterState state) =>
      const SettingsRouteData();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsJobsRouteData on GoRouteData {
  static SettingsJobsRouteData _fromState(GoRouterState state) =>
      const SettingsJobsRouteData();

  @override
  String get location => GoRouteData.$location('/settings/jobs');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
