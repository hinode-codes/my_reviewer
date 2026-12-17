import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';

/// State of the "generate from notes" screen.
class QuizNotesSourceController extends ChangeNotifier {
  QuizNotesSourceController({this.targetDeckId});

  final String? targetDeckId;

  final notesController = TextEditingController();

  bool get canContinue => notesController.text.trim().isNotEmpty;

  void onNotesChanged() => notifyListeners();

  QuizGenerationSource? buildSource() {
    if (!canContinue) return null;
    return QuizGenerationSource(
      sourceText: notesController.text.trim(),
      targetDeckId: targetDeckId,
    );
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }
}
