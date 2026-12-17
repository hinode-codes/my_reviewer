/// Path segment used in the create routes when a brand-new deck is being made.
/// Any other value is the id of the deck that questions are appended to.
const String quizCreateNewDeckTarget = 'new';

String? quizCreateTargetToDeckId(String target) =>
    target == quizCreateNewDeckTarget ? null : target;

String quizCreateDeckIdToTarget(String? deckId) =>
    deckId ?? quizCreateNewDeckTarget;
