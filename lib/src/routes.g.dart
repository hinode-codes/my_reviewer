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
                  navigatorKey: PageViewerShellRouteData.$navigatorKey,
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
            ),
            GoRouteData.$route(
              path: 'questions',
              hasOverriddenOnExit: false,
              factory: $LearnQuestionsRouteData._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'new',
                  hasOverriddenOnExit: false,
                  factory: $LearnQuestionCreateRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: ':questionId/edit',
                  hasOverriddenOnExit: false,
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
                  factory: $LearnDeckEditRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'quiz',
                  hasOverriddenOnExit: false,
                  factory: $LearnDeckQuizRouteData._fromState,
                ),
                GoRouteData.$route(
                  path: 'flashcards',
                  hasOverriddenOnExit: false,
                  factory: $LearnDeckFlashcardsRouteData._fromState,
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
