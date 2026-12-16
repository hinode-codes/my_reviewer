import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/ui/sections/ai_token_section.dart';
import 'package:my_reviewer/src/features/settings/ui/sections/data_section.dart';
import 'package:my_reviewer/src/features/settings/ui/sections/learn_srs_section.dart';
import 'package:my_reviewer/src/features/settings/ui/sections/quiz_generation_section.dart';
import 'package:my_reviewer/src/features/settings/ui/sections/transcription_section.dart';
import 'package:my_reviewer/src/features/settings/ui/widgets/settings_split_scaffold.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:settings_ui/settings_ui.dart';

/// Only composes. Watches nothing, so it never rebuilds after the first frame.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final main = t.settings.main;

    return SettingsSplitScaffold(
      title: main.title,
      initialPaneId: 'transcription',
      groups: [
        SettingsPaneGroup(
          title: main.jobs.section,
          items: [
            SettingsPaneItem(
              id: 'ai-credentials',
              icon: Icons.key_outlined,
              title: main.aiCredentials.title,
              description: main.aiCredentials.description,
              sectionsBuilder: () => const [AiTokenSection()],
            ),
            SettingsPaneItem(
              id: 'transcription',
              icon: Icons.auto_awesome,
              title: main.autoTranscribe.section,
              description: main.autoTranscribe.title,
              sectionsBuilder: () => const [TranscriptionSection()],
            ),
            SettingsPaneItem(
              id: 'quiz-generation',
              icon: Icons.quiz_outlined,
              title: main.quizGeneration.section,
              description: main.quizGeneration.description,
              sectionsBuilder: () => const [QuizGenerationSection()],
            ),
          ],
          extraTiles: [
            SettingsTile.navigation(
              leading: const Icon(Icons.work_history_outlined),
              title: Text(main.jobs.title),
              description: Text(main.jobs.description),
              onPressed: (ctx) => const SettingsJobsRouteData().go(ctx),
            ),
          ],
        ),
        SettingsPaneGroup(
          title: main.learn.section,
          items: [
            SettingsPaneItem(
              id: 'learn-srs',
              icon: Icons.school_outlined,
              title: main.learn.srsSection,
              description: main.learn.srsDescription,
              sectionsBuilder: () => const [
                LearnGoalSection(),
                SrsSettingsSection(),
              ],
            ),
          ],
        ),
        SettingsPaneGroup(
          title: main.data.section,
          items: [
            SettingsPaneItem(
              id: 'data',
              icon: Icons.folder_zip_outlined,
              title: main.data.exportAll.title,
              description: main.data.exportAll.description,
              sectionsBuilder: () => const [DataSection()],
            ),
          ],
        ),
      ],
    );
  }
}
