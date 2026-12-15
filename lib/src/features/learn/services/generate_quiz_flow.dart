import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_generation_config_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_generation_sheet.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Shows the options sheet for [source] and queues the job. Every entry
/// point (group selection, whole group, a deck's "add questions", the Learn
/// tab) calls this with a different source.
///
/// Returns true when a job was queued.
abstract final class GenerateQuizFlow {
  static Future<bool> run(
    BuildContext context, {
    required QuizGenerationSource source,
  }) async {
    final controller = QuizGenerationConfigController(
      source: source,
      questionCount: context.read<SettingsController>().quizQuestionCount,
    );

    try {
      final queued = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: const QuizGenerationSheet(),
        ),
      );

      if (!queued || !context.mounted) {
        return false;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.learn.generate.queued)));

      return true;
    } finally {
      controller.dispose();
    }
  }
}