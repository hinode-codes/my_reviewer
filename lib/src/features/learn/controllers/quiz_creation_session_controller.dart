import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/deck_name_validation.dart';
import 'package:my_reviewer/src/features/learn/models/random_deck_name.dart';

/// Lives in the create shell route, so it outlives every screen of the flow
/// and is disposed only when the whole flow is left. Holds the one thing every
/// method shares: the deck name (or the deck being appended to).
class QuizCreationSessionController extends ChangeNotifier {
  QuizCreationSessionController({this.targetDeckId})
    : deckNameController = TextEditingController(
        text: RandomDeckName.generate(),
      );

  /// Non-null when questions are added to an existing deck. The name step is
  /// skipped in that case.
  final String? targetDeckId;

  final TextEditingController deckNameController;

  bool get isAppending => targetDeckId != null;

  String get deckName => deckNameController.text.trim();

  DeckNameValidation get validation =>
      deckName.isEmpty ? DeckNameValidation.empty : DeckNameValidation.valid;

  bool get canContinue => validation == DeckNameValidation.valid;

  void onNameChanged() => notifyListeners();

  void shuffleName() {
    deckNameController.text = RandomDeckName.generate();
    notifyListeners();
  }

  @override
  void dispose() {
    deckNameController.dispose();
    super.dispose();
  }
}
