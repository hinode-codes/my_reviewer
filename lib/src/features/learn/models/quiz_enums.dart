// features/quizzes/models/quiz_enums.dart
// All of these are stored by name (textEnum). Renaming a value needs a
// migration; adding one does not.
enum QuestionKind { multipleChoice, trueFalse }

enum QuestionDifficulty { easy, medium, hard }

enum QuestionOrigin { builtIn, generated, userMade, imported, manual }

enum OptionRole { correct, distractor }

enum DeckOrigin { builtIn, generated, userMade, imported, manual }

enum DeckCoverKind { icon, image }

enum AttemptMode { flashcards, quiz }

enum AttemptStatus { inProgress, completed, abandoned }

enum AnswerOutcome { correct, incorrect, skipped, reviewed }

enum SrsCardState { newCard, learning, review, relearning }

enum FlashcardRating { again, hard, good, easy }
