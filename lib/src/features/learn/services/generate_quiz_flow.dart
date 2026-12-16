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
    // Read before the first await, while `context` is certainly live.
    final questionCount = context.read<SettingsController>().quizQuestionCount;

    final queued = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider(
        // The route's own subtree creates and disposes the controller.
        // Disposing it after this future completes ran while the exit
        // animation was still drawing the sheet, so a focused TextField was
        // left holding a disposed TextEditingController, which caused the
        // `_dependents.isEmpty` assertion.
        create: (_) => QuizGenerationConfigController(
          source: source,
          questionCount: questionCount,
        ),
        child: const QuizGenerationSheet(),
      ),
    );

    if (queued != true || !context.mounted) {
      return false;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.learn.generate.queued)));

    return true;
  }
}
