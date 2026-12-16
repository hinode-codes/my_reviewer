import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class FlashcardSessionScreen extends StatelessWidget {
  const FlashcardSessionScreen({super.key, required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.learn.main.title)),
      body: Padding(
        padding: const EdgeInsets.all(AppPadding.all),
        child: Center(child: Text('Flashcard session: $deckId')),
      ),
    );
  }
}
