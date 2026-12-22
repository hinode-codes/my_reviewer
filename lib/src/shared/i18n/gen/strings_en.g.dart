///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$common$en common = Translations$common$en._(_root);
	late final Translations$docs$en docs = Translations$docs$en._(_root);
	late final Translations$jobs$en jobs = Translations$jobs$en._(_root);
	late final Translations$learn$en learn = Translations$learn$en._(_root);
	late final Translations$settings$en settings = Translations$settings$en._(_root);
}

// Path: common
class Translations$common$en {
	Translations$common$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'My Reviewer'
	String get title => 'My Reviewer';

	late final Translations$common$navigation$en navigation = Translations$common$navigation$en._(_root);
	late final Translations$common$actions$en actions = Translations$common$actions$en._(_root);
	late final Translations$common$export$en export = Translations$common$export$en._(_root);
	late final Translations$common$status$en status = Translations$common$status$en._(_root);
	late final Translations$common$selection$en selection = Translations$common$selection$en._(_root);
}

// Path: docs
class Translations$docs$en {
	Translations$docs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$main$en main = Translations$docs$main$en._(_root);
	late final Translations$docs$add$en add = Translations$docs$add$en._(_root);
	late final Translations$docs$detail$en detail = Translations$docs$detail$en._(_root);
	late final Translations$docs$scan$en scan = Translations$docs$scan$en._(_root);
	late final Translations$docs$move$en move = Translations$docs$move$en._(_root);
	late final Translations$docs$viewer$en viewer = Translations$docs$viewer$en._(_root);
	late final Translations$docs$transcription$en transcription = Translations$docs$transcription$en._(_root);
}

// Path: jobs
class Translations$jobs$en {
	Translations$jobs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$jobs$transcription$en transcription = Translations$jobs$transcription$en._(_root);
}

// Path: learn
class Translations$learn$en {
	Translations$learn$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$learn$main$en main = Translations$learn$main$en._(_root);
	late final Translations$learn$deckDetail$en deckDetail = Translations$learn$deckDetail$en._(_root);
	late final Translations$learn$deckEdit$en deckEdit = Translations$learn$deckEdit$en._(_root);
	late final Translations$learn$generate$en generate = Translations$learn$generate$en._(_root);
	late final Translations$learn$create$en create = Translations$learn$create$en._(_root);
	late final Translations$learn$sourcePicker$en sourcePicker = Translations$learn$sourcePicker$en._(_root);
	late final Translations$learn$questionBank$en questionBank = Translations$learn$questionBank$en._(_root);
	late final Translations$learn$questionEdit$en questionEdit = Translations$learn$questionEdit$en._(_root);
	late final Translations$learn$attemptResumeDialog$en attemptResumeDialog = Translations$learn$attemptResumeDialog$en._(_root);
	late final Translations$learn$flashcards$en flashcards = Translations$learn$flashcards$en._(_root);
	late final Translations$learn$quizSession$en quizSession = Translations$learn$quizSession$en._(_root);
}

// Path: settings
class Translations$settings$en {
	Translations$settings$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$settings$main$en main = Translations$settings$main$en._(_root);
	late final Translations$settings$model$en model = Translations$settings$model$en._(_root);
	late final Translations$settings$autoTranscribe$en autoTranscribe = Translations$settings$autoTranscribe$en._(_root);
	late final Translations$settings$learn$en learn = Translations$settings$learn$en._(_root);
	late final Translations$settings$jobs$en jobs = Translations$settings$jobs$en._(_root);
}

// Path: common.navigation
class Translations$common$navigation$en {
	Translations$common$navigation$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Documents'
	String get docs => 'Documents';

	/// en: 'Learn'
	String get learn => 'Learn';

	/// en: 'Settings'
	String get settings => 'Settings';
}

// Path: common.actions
class Translations$common$actions$en {
	Translations$common$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Try again'
	String get retry => 'Try again';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Proceed'
	String get proceed => 'Proceed';

	/// en: 'Done'
	String get done => 'Done';

	/// en: 'Hide'
	String get hide => 'Hide';

	/// en: 'Keep'
	String get keep => 'Keep';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Copied to clipboard'
	String get copied => 'Copied to clipboard';

	/// en: 'Copy'
	String get copy => 'Copy';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Undo'
	String get undo => 'Undo';

	/// en: 'Redo'
	String get redo => 'Redo';

	/// en: 'Discard'
	String get discard => 'Discard';
}

// Path: common.export
class Translations$common$export$en {
	Translations$common$export$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$common$export$actions$en actions = Translations$common$export$actions$en._(_root);

	/// en: 'Saved {fileName}'
	String saved({required Object fileName}) => 'Saved ${fileName}';

	/// en: 'Saved {fileName} to gallery'
	String savedToGallery({required Object fileName}) => 'Saved ${fileName} to gallery';

	/// en: 'Failed to save: {error}'
	String failedToSave({required Object error}) => 'Failed to save: ${error}';

	/// en: 'Failed to share: {error}'
	String failedToShare({required Object error}) => 'Failed to share: ${error}';
}

// Path: common.status
class Translations$common$status$en {
	Translations$common$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Successful operation'
	String get success => 'Successful operation';

	/// en: 'Something went wrong'
	String get failed => 'Something went wrong';

	/// en: 'Preparing... please wait'
	String get preparing => 'Preparing... please wait';

	/// en: 'Finishing up...'
	String get finishing => 'Finishing up...';

	/// en: 'Processing... {count: int} / {total: int}'
	String processing({required int count, required int total}) => 'Processing... ${count} / ${total}';

	/// en: 'Loading...'
	String get loading => 'Loading...';
}

// Path: common.selection
class Translations$common$selection$en {
	Translations$common$selection$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$common$selection$tooltips$en tooltips = Translations$common$selection$tooltips$en._(_root);
	late final Translations$common$selection$semantics$en semantics = Translations$common$selection$semantics$en._(_root);
	late final Translations$common$selection$status$en status = Translations$common$selection$status$en._(_root);
	late final Translations$common$selection$dialogs$en dialogs = Translations$common$selection$dialogs$en._(_root);
}

// Path: docs.main
class Translations$docs$main$en {
	Translations$docs$main$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Documents'
	String get title => _root.common.navigation.docs;

	late final Translations$docs$main$actions$en actions = Translations$docs$main$actions$en._(_root);
	late final Translations$docs$main$status$en status = Translations$docs$main$status$en._(_root);
	late final Translations$docs$main$empty$en empty = Translations$docs$main$empty$en._(_root);
	late final Translations$docs$main$errors$en errors = Translations$docs$main$errors$en._(_root);
}

// Path: docs.add
class Translations$docs$add$en {
	Translations$docs$add$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add Group'
	String get title => 'Add Group';

	/// en: 'Choose how you want to start this group.'
	String get subtitle => 'Choose how you want to start this group.';

	late final Translations$docs$add$methods$en methods = Translations$docs$add$methods$en._(_root);
	late final Translations$docs$add$create$en create = Translations$docs$add$create$en._(_root);
}

// Path: docs.detail
class Translations$docs$detail$en {
	Translations$docs$detail$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$detail$actions$en actions = Translations$docs$detail$actions$en._(_root);
	late final Translations$docs$detail$tooltips$en tooltips = Translations$docs$detail$tooltips$en._(_root);
	late final Translations$docs$detail$empty$en empty = Translations$docs$detail$empty$en._(_root);
}

// Path: docs.scan
class Translations$docs$scan$en {
	Translations$docs$scan$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan Document'
	String get title => 'Scan Document';

	late final Translations$docs$scan$empty$en empty = Translations$docs$scan$empty$en._(_root);
	late final Translations$docs$scan$dialogs$en dialogs = Translations$docs$scan$dialogs$en._(_root);
	late final Translations$docs$scan$preview$en preview = Translations$docs$scan$preview$en._(_root);
	late final Translations$docs$scan$save$en save = Translations$docs$scan$save$en._(_root);
}

// Path: docs.move
class Translations$docs$move$en {
	Translations$docs$move$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$move$tooltips$en tooltips = Translations$docs$move$tooltips$en._(_root);
	late final Translations$docs$move$sheet$en sheet = Translations$docs$move$sheet$en._(_root);
	late final Translations$docs$move$errors$en errors = Translations$docs$move$errors$en._(_root);
	late final Translations$docs$move$dialogs$en dialogs = Translations$docs$move$dialogs$en._(_root);
}

// Path: docs.viewer
class Translations$docs$viewer$en {
	Translations$docs$viewer$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$viewer$actions$en actions = Translations$docs$viewer$actions$en._(_root);
	late final Translations$docs$viewer$dialogs$en dialogs = Translations$docs$viewer$dialogs$en._(_root);
	late final Translations$docs$viewer$details$en details = Translations$docs$viewer$details$en._(_root);
}

// Path: docs.transcription
class Translations$docs$transcription$en {
	Translations$docs$transcription$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcription'
	String get exportFallbackTitle => 'Transcription';

	late final Translations$docs$transcription$illegible$en illegible = Translations$docs$transcription$illegible$en._(_root);
	late final Translations$docs$transcription$actions$en actions = Translations$docs$transcription$actions$en._(_root);
	late final Translations$docs$transcription$status$en status = Translations$docs$transcription$status$en._(_root);
	late final Translations$docs$transcription$dialogs$en dialogs = Translations$docs$transcription$dialogs$en._(_root);
	late final Translations$docs$transcription$empty$en empty = Translations$docs$transcription$empty$en._(_root);
	late final Translations$docs$transcription$errors$en errors = Translations$docs$transcription$errors$en._(_root);
	late final Translations$docs$transcription$stats$en stats = Translations$docs$transcription$stats$en._(_root);
}

// Path: jobs.transcription
class Translations$jobs$transcription$en {
	Translations$jobs$transcription$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcribing documents'
	String get title => 'Transcribing documents';

	/// en: 'Turning scanned documents into readable text.'
	String get message => 'Turning scanned documents into readable text.';
}

// Path: learn.main
class Translations$learn$main$en {
	Translations$learn$main$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Learn'
	String get title => _root.common.navigation.learn;

	late final Translations$learn$main$stats$en stats = Translations$learn$main$stats$en._(_root);
	late final Translations$learn$main$focusArea$en focusArea = Translations$learn$main$focusArea$en._(_root);
	late final Translations$learn$main$progress$en progress = Translations$learn$main$progress$en._(_root);
	late final Translations$learn$main$actions$en actions = Translations$learn$main$actions$en._(_root);
	late final Translations$learn$main$helpDialog$en helpDialog = Translations$learn$main$helpDialog$en._(_root);
	late final Translations$learn$main$decks$en decks = Translations$learn$main$decks$en._(_root);
	late final Translations$learn$main$empty$en empty = Translations$learn$main$empty$en._(_root);
}

// Path: learn.deckDetail
class Translations$learn$deckDetail$en {
	Translations$learn$deckDetail$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$learn$deckDetail$cover$en cover = Translations$learn$deckDetail$cover$en._(_root);
	late final Translations$learn$deckDetail$modes$en modes = Translations$learn$deckDetail$modes$en._(_root);
}

// Path: learn.deckEdit
class Translations$learn$deckEdit$en {
	Translations$learn$deckEdit$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit Deck'
	String get title => 'Edit Deck';

	late final Translations$learn$deckEdit$leaveDialog$en leaveDialog = Translations$learn$deckEdit$leaveDialog$en._(_root);
	late final Translations$learn$deckEdit$renameSection$en renameSection = Translations$learn$deckEdit$renameSection$en._(_root);
	late final Translations$learn$deckEdit$removeQuestionDialog$en removeQuestionDialog = Translations$learn$deckEdit$removeQuestionDialog$en._(_root);
	late final Translations$learn$deckEdit$questionsSection$en questionsSection = Translations$learn$deckEdit$questionsSection$en._(_root);
	late final Translations$learn$deckEdit$questionDialog$en questionDialog = Translations$learn$deckEdit$questionDialog$en._(_root);
	late final Translations$learn$deckEdit$addFlow$en addFlow = Translations$learn$deckEdit$addFlow$en._(_root);
	late final Translations$learn$deckEdit$saveDialog$en saveDialog = Translations$learn$deckEdit$saveDialog$en._(_root);
	late final Translations$learn$deckEdit$validation$en validation = Translations$learn$deckEdit$validation$en._(_root);
}

// Path: learn.generate
class Translations$learn$generate$en {
	Translations$learn$generate$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create Deck'
	String get title => 'Create Deck';

	/// en: 'Deck generation has been queued'
	String get queued => 'Deck generation has been queued';

	/// en: 'Deck name (optional)'
	String get deckName => 'Deck name (optional)';

	/// en: 'e.g., Biology Chapter 4, Chemical Preparations...'
	String get deckNameHint => 'e.g., Biology Chapter 4, Chemical Preparations...';

	late final Translations$learn$generate$source$en source = Translations$learn$generate$source$en._(_root);

	/// en: '(one) {1 question} (other) {{n} questions}'
	String questionCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 question',
		other: '${n} questions',
	);

	/// en: 'Change this in Settings.'
	String get questionCountHint => 'Change this in Settings.';

	late final Translations$learn$generate$kinds$en kinds = Translations$learn$generate$kinds$en._(_root);
	late final Translations$learn$generate$difficulty$en difficulty = Translations$learn$generate$difficulty$en._(_root);
	late final Translations$learn$generate$instructions$en instructions = Translations$learn$generate$instructions$en._(_root);
	late final Translations$learn$generate$actions$en actions = Translations$learn$generate$actions$en._(_root);
	late final Translations$learn$generate$errors$en errors = Translations$learn$generate$errors$en._(_root);
}

// Path: learn.create
class Translations$learn$create$en {
	Translations$learn$create$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$learn$create$name$en name = Translations$learn$create$name$en._(_root);
	late final Translations$learn$create$quickScan$en quickScan = Translations$learn$create$quickScan$en._(_root);
	late final Translations$learn$create$methods$en methods = Translations$learn$create$methods$en._(_root);
	late final Translations$learn$create$documents$en documents = Translations$learn$create$documents$en._(_root);
	late final Translations$learn$create$notes$en notes = Translations$learn$create$notes$en._(_root);
	late final Translations$learn$create$generateOptions$en generateOptions = Translations$learn$create$generateOptions$en._(_root);
	late final Translations$learn$create$importJson$en importJson = Translations$learn$create$importJson$en._(_root);
	late final Translations$learn$create$selectExisting$en selectExisting = Translations$learn$create$selectExisting$en._(_root);
	late final Translations$learn$create$rules$en rules = Translations$learn$create$rules$en._(_root);
}

// Path: learn.sourcePicker
class Translations$learn$sourcePicker$en {
	Translations$learn$sourcePicker$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create Deck'
	String get title => 'Create Deck';

	/// en: 'Choose a source to generate a new quiz or import questions.'
	String get subtitle => 'Choose a source to generate a new quiz or import questions.';

	/// en: 'Add Questions'
	String get appendTitle => 'Add Questions';

	/// en: 'A used document is not included in the options for generation. Select existing questions instead.'
	String get appendDisclaimer => 'A used document is not included in the options for generation. Select existing questions instead.';

	late final Translations$learn$sourcePicker$modes$en modes = Translations$learn$sourcePicker$modes$en._(_root);
	late final Translations$learn$sourcePicker$tabs$en tabs = Translations$learn$sourcePicker$tabs$en._(_root);

	/// en: '{pages} pages · {transcribed} transcribed'
	String groupMeta({required Object pages, required Object transcribed}) => '${pages} pages · ${transcribed} transcribed';

	late final Translations$learn$sourcePicker$actions$en actions = Translations$learn$sourcePicker$actions$en._(_root);
	late final Translations$learn$sourcePicker$existingSection$en existingSection = Translations$learn$sourcePicker$existingSection$en._(_root);
	late final Translations$learn$sourcePicker$notesInput$en notesInput = Translations$learn$sourcePicker$notesInput$en._(_root);
	late final Translations$learn$sourcePicker$importSection$en importSection = Translations$learn$sourcePicker$importSection$en._(_root);
	late final Translations$learn$sourcePicker$empty$en empty = Translations$learn$sourcePicker$empty$en._(_root);
	late final Translations$learn$sourcePicker$errors$en errors = Translations$learn$sourcePicker$errors$en._(_root);
}

// Path: learn.questionBank
class Translations$learn$questionBank$en {
	Translations$learn$questionBank$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All Questions'
	String get title => 'All Questions';

	/// en: 'Add question'
	String get addQuestionTooltip => 'Add question';

	/// en: 'No questions in your question bank yet.'
	String get empty => 'No questions in your question bank yet.';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';

	late final Translations$learn$questionBank$dialog$en dialog = Translations$learn$questionBank$dialog$en._(_root);
	late final Translations$learn$questionBank$minQuestionsDialog$en minQuestionsDialog = Translations$learn$questionBank$minQuestionsDialog$en._(_root);
	late final Translations$learn$questionBank$deleteDialog$en deleteDialog = Translations$learn$questionBank$deleteDialog$en._(_root);
	late final Translations$learn$questionBank$removeFromDecksSheet$en removeFromDecksSheet = Translations$learn$questionBank$removeFromDecksSheet$en._(_root);

	/// en: 'All questions'
	String get sectionTitle => 'All questions';

	late final Translations$learn$questionBank$deleteSelectedDialog$en deleteSelectedDialog = Translations$learn$questionBank$deleteSelectedDialog$en._(_root);
}

// Path: learn.questionEdit
class Translations$learn$questionEdit$en {
	Translations$learn$questionEdit$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit Question'
	String get title => 'Edit Question';

	/// en: 'Add Question'
	String get createTitle => 'Add Question';

	/// en: 'Question'
	String get promptLabel => 'Question';

	/// en: 'Enter the question prompt...'
	String get promptHint => 'Enter the question prompt...';

	/// en: 'Question prompt cannot be empty.'
	String get promptRequired => 'Question prompt cannot be empty.';

	/// en: 'Category'
	String get categoryLabel => 'Category';

	/// en: 'Choose existing'
	String get existingCategoryMode => 'Choose existing';

	/// en: 'Add new'
	String get newCategoryMode => 'Add new';

	/// en: 'Select a category'
	String get selectCategoryHint => 'Select a category';

	/// en: 'Enter new category name...'
	String get newCategoryHint => 'Enter new category name...';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';

	/// en: 'Difficulty'
	String get difficultyLabel => 'Difficulty';

	/// en: 'Question type'
	String get kindLabel => 'Question type';

	/// en: 'Choices & correct answer'
	String get optionsLabel => 'Choices & correct answer';

	/// en: 'Select the correct answer.'
	String get trueFalseHint => 'Select the correct answer.';

	/// en: 'Select one or more correct answers.'
	String get multipleChoiceHint => 'Select one or more correct answers.';

	/// en: 'Correct answer'
	String get identificationAnswerLabel => 'Correct answer';

	/// en: 'Enter the answer to be typed.'
	String get identificationHint => 'Enter the answer to be typed.';

	/// en: 'Expected answer'
	String get identificationAnswerHint => 'Expected answer';

	/// en: 'Blanks & answers'
	String get blanksLabel => 'Blanks & answers';

	/// en: 'Add each blank in order and enter its expected answer.'
	String get fillInTheBlankHint => 'Add each blank in order and enter its expected answer.';

	/// en: 'Blank {n} label (optional)'
	String blankLabelHint({required Object n}) => 'Blank ${n} label (optional)';

	/// en: 'Answer for blank {n}'
	String blankAnswerHint({required Object n}) => 'Answer for blank ${n}';

	/// en: 'Choice {n}'
	String optionHint({required Object n}) => 'Choice ${n}';

	/// en: 'Add choice'
	String get addOption => 'Add choice';

	/// en: 'Add blank'
	String get addBlank => 'Add blank';

	/// en: 'Remove choice'
	String get removeOptionTooltip => 'Remove choice';

	late final Translations$learn$questionEdit$validation$en validation = Translations$learn$questionEdit$validation$en._(_root);
	late final Translations$learn$questionEdit$saveDialog$en saveDialog = Translations$learn$questionEdit$saveDialog$en._(_root);
	late final Translations$learn$questionEdit$createSaveDialog$en createSaveDialog = Translations$learn$questionEdit$createSaveDialog$en._(_root);
}

// Path: learn.attemptResumeDialog
class Translations$learn$attemptResumeDialog$en {
	Translations$learn$attemptResumeDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Continue flashcards?'
	String get flashcardsTitle => 'Continue flashcards?';

	/// en: 'Continue quiz?'
	String get quizTitle => 'Continue quiz?';

	/// en: 'You have an unfinished session ({answered} of {total} completed). Would you like to continue where you left off or restart?'
	String message({required Object answered, required Object total}) => 'You have an unfinished session (${answered} of ${total} completed). Would you like to continue where you left off or restart?';

	/// en: 'Continue'
	String get continueAction => 'Continue';

	/// en: 'Restart'
	String get restartAction => 'Restart';
}

// Path: learn.flashcards
class Translations$learn$flashcards$en {
	Translations$learn$flashcards$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Flashcards'
	String get defaultTitle => 'Flashcards';

	/// en: 'Cards left: {count}'
	String cardsLeft({required Object count}) => 'Cards left: ${count}';

	/// en: 'Tap card to reveal answer'
	String get tapToFlip => 'Tap card to reveal answer';

	/// en: 'How well did you remember this?'
	String get rateSectionTitle => 'How well did you remember this?';

	late final Translations$learn$flashcards$ratings$en ratings = Translations$learn$flashcards$ratings$en._(_root);
	late final Translations$learn$flashcards$ratingTooltips$en ratingTooltips = Translations$learn$flashcards$ratingTooltips$en._(_root);
	late final Translations$learn$flashcards$caughtUp$en caughtUp = Translations$learn$flashcards$caughtUp$en._(_root);
	late final Translations$learn$flashcards$complete$en complete = Translations$learn$flashcards$complete$en._(_root);
}

// Path: learn.quizSession
class Translations$learn$quizSession$en {
	Translations$learn$quizSession$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Quiz'
	String get title => 'Quiz';

	/// en: 'This deck has no questions yet.'
	String get emptyDeck => 'This deck has no questions yet.';

	/// en: 'Back to deck'
	String get backToDeck => 'Back to deck';

	/// en: '{current} / {total}'
	String questionCounter({required Object current, required Object total}) => '${current} / ${total}';

	/// en: '{correct}/{answered}'
	String accuracyChip({required Object correct, required Object answered}) => '${correct}/${answered}';

	/// en: 'Skip'
	String get skipAction => 'Skip';

	/// en: 'Next'
	String get nextAction => 'Next';

	/// en: 'Submit'
	String get submitAction => 'Submit';

	/// en: 'Type your answer'
	String get identificationHint => 'Type your answer';

	/// en: 'Blank {number}'
	String blankFallback({required Object number}) => 'Blank ${number}';

	/// en: 'Your answer'
	String get yourAnswerBadge => 'Your answer';

	/// en: 'Your choice'
	String get yourChoiceBadge => 'Your choice';

	/// en: 'Correct answer'
	String get correctAnswerLabel => 'Correct answer';

	/// en: 'No answer'
	String get noAnswer => 'No answer';

	late final Translations$learn$quizSession$resumePrompt$en resumePrompt = Translations$learn$quizSession$resumePrompt$en._(_root);
	late final Translations$learn$quizSession$retryPrompt$en retryPrompt = Translations$learn$quizSession$retryPrompt$en._(_root);
	late final Translations$learn$quizSession$results$en results = Translations$learn$quizSession$results$en._(_root);
}

// Path: settings.main
class Translations$settings$main$en {
	Translations$settings$main$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Settings'
	String get title => _root.common.navigation.settings;

	late final Translations$settings$main$data$en data = Translations$settings$main$data$en._(_root);
	late final Translations$settings$main$aiCredentials$en aiCredentials = Translations$settings$main$aiCredentials$en._(_root);
	late final Translations$settings$main$autoTranscribe$en autoTranscribe = Translations$settings$main$autoTranscribe$en._(_root);
	late final Translations$settings$main$quizGeneration$en quizGeneration = Translations$settings$main$quizGeneration$en._(_root);
	late final Translations$settings$main$prompt$en prompt = Translations$settings$main$prompt$en._(_root);
	late final Translations$settings$main$learn$en learn = Translations$settings$main$learn$en._(_root);
	late final Translations$settings$main$jobs$en jobs = Translations$settings$main$jobs$en._(_root);
}

// Path: settings.model
class Translations$settings$model$en {
	Translations$settings$model$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Offline AI Model'
	String get section => 'Offline AI Model';

	/// en: 'Qwen3-VL Handwriting Model'
	String get name => 'Qwen3-VL Handwriting Model';

	late final Translations$settings$model$actions$en actions = Translations$settings$model$actions$en._(_root);
	late final Translations$settings$model$wifiOnly$en wifiOnly = Translations$settings$model$wifiOnly$en._(_root);
	late final Translations$settings$model$status$en status = Translations$settings$model$status$en._(_root);
}

// Path: settings.autoTranscribe
class Translations$settings$autoTranscribe$en {
	Translations$settings$autoTranscribe$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcription'
	String get section => 'Transcription';

	/// en: 'Auto-transcribe new documents'
	String get title => 'Auto-transcribe new documents';

	/// en: 'Start transcribing as soon as a scan is saved'
	String get description => 'Start transcribing as soon as a scan is saved';
}

// Path: settings.learn
class Translations$settings$learn$en {
	Translations$settings$learn$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Learn'
	String get section => 'Learn';

	late final Translations$settings$learn$dailyGoal$en dailyGoal = Translations$settings$learn$dailyGoal$en._(_root);
	late final Translations$settings$learn$quizQuestionCount$en quizQuestionCount = Translations$settings$learn$quizQuestionCount$en._(_root);
}

// Path: settings.jobs
class Translations$settings$jobs$en {
	Translations$settings$jobs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Background Jobs'
	String get title => 'Background Jobs';

	late final Translations$settings$jobs$filters$en filters = Translations$settings$jobs$filters$en._(_root);
	late final Translations$settings$jobs$types$en types = Translations$settings$jobs$types$en._(_root);
	late final Translations$settings$jobs$status$en status = Translations$settings$jobs$status$en._(_root);

	/// en: '{created} questions created'
	String quizSucceeded({required Object created}) => '${created} questions created';

	late final Translations$settings$jobs$actions$en actions = Translations$settings$jobs$actions$en._(_root);
	late final Translations$settings$jobs$details$en details = Translations$settings$jobs$details$en._(_root);
	late final Translations$settings$jobs$empty$en empty = Translations$settings$jobs$empty$en._(_root);
}

// Path: common.export.actions
class Translations$common$export$actions$en {
	Translations$common$export$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Download'
	String get download => 'Download';

	/// en: 'Save to gallery'
	String get saveToGallery => 'Save to gallery';

	/// en: 'Copy text'
	String get copy => 'Copy text';

	/// en: 'Share via...'
	String get share => 'Share via...';
}

// Path: common.selection.tooltips
class Translations$common$selection$tooltips$en {
	Translations$common$selection$tooltips$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cancel selection'
	String get close => 'Cancel selection';

	/// en: 'Select items to delete.'
	String get deleteInactive => 'Select items to delete.';

	/// en: 'Delete selected items.'
	String get deleteActive => 'Delete selected items.';

	/// en: 'Select all items.'
	String get selectAll => 'Select all items.';

	/// en: 'Deselect all items.'
	String get deselectAll => 'Deselect all items.';

	/// en: 'Move selected'
	String get move => 'Move selected';
}

// Path: common.selection.semantics
class Translations$common$selection$semantics$en {
	Translations$common$selection$semantics$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Select this tile'
	String get select => 'Select this tile';

	/// en: 'Deselect this tile'
	String get deselect => 'Deselect this tile';

	/// en: 'You have entered selection mode. This tile has been selected. Please select or deselect other tiles.'
	String get startSelecting => 'You have entered selection mode. This tile has been selected. Please select or deselect other tiles.';
}

// Path: common.selection.status
class Translations$common$selection$status$en {
	Translations$common$selection$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '{count: int} / {total: int} selected'
	String selected({required int count, required int total}) => '${count} / ${total} selected';
}

// Path: common.selection.dialogs
class Translations$common$selection$dialogs$en {
	Translations$common$selection$dialogs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$common$selection$dialogs$delete$en delete = Translations$common$selection$dialogs$delete$en._(_root);
}

// Path: docs.main.actions
class Translations$docs$main$actions$en {
	Translations$docs$main$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan a document'
	String get scan => 'Scan a document';

	/// en: 'Add Group'
	String get addGroup => 'Add Group';
}

// Path: docs.main.status
class Translations$docs$main$status$en {
	Translations$docs$main$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(zero) {No documents} (one) {{n} document} (other) {{n} documents}'
	String documentCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'No documents',
		one: '${n} document',
		other: '${n} documents',
	);
}

// Path: docs.main.empty
class Translations$docs$main$empty$en {
	Translations$docs$main$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No documents found. Tap the button below to scan a document.'
	String get message => 'No documents found. Tap the button below to scan a document.';
}

// Path: docs.main.errors
class Translations$docs$main$errors$en {
	Translations$docs$main$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Snapshot error: {error}'
	String snapshot({required Object error}) => 'Snapshot error: ${error}';
}

// Path: docs.add.methods
class Translations$docs$add$methods$en {
	Translations$docs$add$methods$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$add$methods$scan$en scan = Translations$docs$add$methods$scan$en._(_root);
	late final Translations$docs$add$methods$create$en create = Translations$docs$add$methods$create$en._(_root);
}

// Path: docs.add.create
class Translations$docs$add$create$en {
	Translations$docs$add$create$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create Group'
	String get title => 'Create Group';

	/// en: 'Give your new group a name. You can scan or move pages into it later.'
	String get subtitle => 'Give your new group a name. You can scan or move pages into it later.';

	late final Translations$docs$add$create$actions$en actions = Translations$docs$add$create$actions$en._(_root);
	late final Translations$docs$add$create$errors$en errors = Translations$docs$add$create$errors$en._(_root);
}

// Path: docs.detail.actions
class Translations$docs$detail$actions$en {
	Translations$docs$detail$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit Group'
	String get edit => 'Edit Group';
}

// Path: docs.detail.tooltips
class Translations$docs$detail$tooltips$en {
	Translations$docs$detail$tooltips$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit this document group'
	String get edit => 'Edit this document group';
}

// Path: docs.detail.empty
class Translations$docs$detail$empty$en {
	Translations$docs$detail$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No documents found in this group.'
	String get message => 'No documents found in this group.';
}

// Path: docs.scan.empty
class Translations$docs$scan$empty$en {
	Translations$docs$scan$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No documents captured.'
	String get message => 'No documents captured.';

	/// en: 'Scan new documents'
	String get action => 'Scan new documents';
}

// Path: docs.scan.dialogs
class Translations$docs$scan$dialogs$en {
	Translations$docs$scan$dialogs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$scan$dialogs$discard$en discard = Translations$docs$scan$dialogs$discard$en._(_root);
}

// Path: docs.scan.preview
class Translations$docs$scan$preview$en {
	Translations$docs$scan$preview$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '{current: int} / {total: int}'
	String title({required int current, required int total}) => '${current} / ${total}';

	late final Translations$docs$scan$preview$actions$en actions = Translations$docs$scan$preview$actions$en._(_root);
	late final Translations$docs$scan$preview$tooltips$en tooltips = Translations$docs$scan$preview$tooltips$en._(_root);
	late final Translations$docs$scan$preview$fields$en fields = Translations$docs$scan$preview$fields$en._(_root);
	late final Translations$docs$scan$preview$empty$en empty = Translations$docs$scan$preview$empty$en._(_root);
	late final Translations$docs$scan$preview$bottomSheet$en bottomSheet = Translations$docs$scan$preview$bottomSheet$en._(_root);
}

// Path: docs.scan.save
class Translations$docs$scan$save$en {
	Translations$docs$scan$save$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$scan$save$actions$en actions = Translations$docs$scan$save$actions$en._(_root);
	late final Translations$docs$scan$save$status$en status = Translations$docs$scan$save$status$en._(_root);
}

// Path: docs.move.tooltips
class Translations$docs$move$tooltips$en {
	Translations$docs$move$tooltips$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Move'
	String get page => 'Move';
}

// Path: docs.move.sheet
class Translations$docs$move$sheet$en {
	Translations$docs$move$sheet$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Move page to…} (other) {Move {n} pages to…}'
	String title({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Move page to…',
		other: 'Move ${n} pages to…',
	);

	/// en: 'There are no other groups to move to.'
	String get empty => 'There are no other groups to move to.';
}

// Path: docs.move.errors
class Translations$docs$move$errors$en {
	Translations$docs$move$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'A selected page is being transcribed. Try again when it finishes.'
	String get transcribing => 'A selected page is being transcribed. Try again when it finishes.';
}

// Path: docs.move.dialogs
class Translations$docs$move$dialogs$en {
	Translations$docs$move$dialogs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$move$dialogs$confirm$en confirm = Translations$docs$move$dialogs$confirm$en._(_root);
}

// Path: docs.viewer.actions
class Translations$docs$viewer$actions$en {
	Translations$docs$viewer$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Details'
	String get details => 'Details';

	/// en: 'More'
	String get more => 'More';
}

// Path: docs.viewer.dialogs
class Translations$docs$viewer$dialogs$en {
	Translations$docs$viewer$dialogs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$viewer$dialogs$editName$en editName = Translations$docs$viewer$dialogs$editName$en._(_root);
}

// Path: docs.viewer.details
class Translations$docs$viewer$details$en {
	Translations$docs$viewer$details$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Has no transcriptions'
	String get noTranscription => 'Has no transcriptions';

	/// en: 'Resuming transcription...'
	String get resuming => 'Resuming transcription...';

	/// en: '~{duration} read'
	String readTime({required Object duration}) => '~${duration} read';

	/// en: 'Transcribed in {duration}'
	String transcribeTime({required Object duration}) => 'Transcribed in ${duration}';

	/// en: 'Path: {path}'
	String path({required Object path}) => 'Path: ${path}';

	/// en: 'Transcription path: {path}'
	String transcriptionPath({required Object path}) => 'Transcription path: ${path}';
}

// Path: docs.transcription.illegible
class Translations$docs$transcription$illegible$en {
	Translations$docs$transcription$illegible$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Unclear word'
	String get title => 'Unclear word';

	/// en: 'Type what it says'
	String get inputHint => 'Type what it says';

	/// en: 'Apply'
	String get apply => 'Apply';

	/// en: 'Keep as is'
	String get keep => 'Keep as is';

	/// en: 'Looking for suggestions…'
	String get suggestionsLoading => 'Looking for suggestions…';

	/// en: 'No suggestions found.'
	String get suggestionsNone => 'No suggestions found.';

	/// en: 'Please enter a replacement'
	String get emptyError => 'Please enter a replacement';

	late final Translations$docs$transcription$illegible$confirm$en confirm = Translations$docs$transcription$illegible$confirm$en._(_root);
}

// Path: docs.transcription.actions
class Translations$docs$transcription$actions$en {
	Translations$docs$transcription$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcription'
	String get view => 'Transcription';

	/// en: 'Image'
	String get viewImage => 'Image';

	/// en: 'Re-transcribe page'
	String get retranscribe => 'Re-transcribe page';

	/// en: 'Add to Queue'
	String get start => 'Add to Queue';

	/// en: 'Go to Queue'
	String get goToQueue => 'Go to Queue';

	/// en: 'Retry Transcription'
	String get retry => 'Retry Transcription';

	/// en: 'Share'
	String get export => 'Share';

	/// en: 'Reading mode'
	String get readingMode => 'Reading mode';

	/// en: 'Exit reading mode'
	String get exitReadingMode => 'Exit reading mode';

	/// en: 'Transcribe'
	String get transcribeAgain => 'Transcribe';
}

// Path: docs.transcription.status
class Translations$docs$transcription$status$en {
	Translations$docs$transcription$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Waiting in transcription queue...'
	String get queued => 'Waiting in transcription queue...';

	/// en: 'Waiting in queue (#{position: int})'
	String queuedAtPosition({required int position}) => 'Waiting in queue (#${position})';

	/// en: 'This page will be transcribed automatically when it reaches the front of the queue.'
	String get queuedDescription => 'This page will be transcribed automatically when it reaches the front of the queue.';

	/// en: 'Transcribing page...'
	String get streaming => 'Transcribing page...';

	/// en: 'Preparing on-device OCR model...'
	String get warmingUp => 'Preparing on-device OCR model...';

	/// en: 'Partial transcription so far'
	String get partialPreview => 'Partial transcription so far';

	/// en: 'Retrying the transcription...'
	String get retrying => 'Retrying the transcription...';

	/// en: 'Retry {attempt} of {max}'
	String retryAttempt({required Object attempt, required Object max}) => 'Retry ${attempt} of ${max}';

	/// en: 'Will retry as soon as possible after the timer. Retry {attempt} of {max}'
	String retryAttemptBody({required Object attempt, required Object max}) => 'Will retry as soon as possible after the timer. Retry ${attempt} of ${max}';

	/// en: 'Transcription cancelled'
	String get cancelled => 'Transcription cancelled';
}

// Path: docs.transcription.dialogs
class Translations$docs$transcription$dialogs$en {
	Translations$docs$transcription$dialogs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$transcription$dialogs$transcribeAgain$en transcribeAgain = Translations$docs$transcription$dialogs$transcribeAgain$en._(_root);
}

// Path: docs.transcription.empty
class Translations$docs$transcription$empty$en {
	Translations$docs$transcription$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No Transcription Yet'
	String get title => 'No Transcription Yet';

	/// en: 'Transcribe this scanned page offline to view it as text.'
	String get message => 'Transcribe this scanned page offline to view it as text.';
}

// Path: docs.transcription.errors
class Translations$docs$transcription$errors$en {
	Translations$docs$transcription$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcription Failed'
	String get failedTitle => 'Transcription Failed';

	/// en: 'Failed to load this transcription.'
	String get failedToLoadView => 'Failed to load this transcription.';
}

// Path: docs.transcription.stats
class Translations$docs$transcription$stats$en {
	Translations$docs$transcription$stats$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {{n} word} (other) {{n} words}'
	String wordCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} word',
		other: '${n} words',
	);

	/// en: '~{seconds: int}s read'
	String readTime({required int seconds}) => '~${seconds}s read';

	/// en: 'Transcribed in {seconds: int}s'
	String transcribeTime({required int seconds}) => 'Transcribed in ${seconds}s';
}

// Path: learn.main.stats
class Translations$learn$main$stats$en {
	Translations$learn$main$stats$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Quiz Stats'
	String get title => 'Quiz Stats';

	/// en: 'No quiz stats yet'
	String get emptyTitle => 'No quiz stats yet';

	/// en: 'Finish at least one quiz to see your average score, consistency, and progress by deck.'
	String get emptySubtitle => 'Finish at least one quiz to see your average score, consistency, and progress by deck.';

	/// en: 'Back to Learn'
	String get backToLearn => 'Back to Learn';

	/// en: 'Deleted deck'
	String get deletedDeck => 'Deleted deck';

	late final Translations$learn$main$stats$selection$en selection = Translations$learn$main$stats$selection$en._(_root);
	late final Translations$learn$main$stats$overview$en overview = Translations$learn$main$stats$overview$en._(_root);
	late final Translations$learn$main$stats$consistency$en consistency = Translations$learn$main$stats$consistency$en._(_root);
	late final Translations$learn$main$stats$trend$en trend = Translations$learn$main$stats$trend$en._(_root);
	late final Translations$learn$main$stats$categories$en categories = Translations$learn$main$stats$categories$en._(_root);
	late final Translations$learn$main$stats$decks$en decks = Translations$learn$main$stats$decks$en._(_root);
	late final Translations$learn$main$stats$deckDetail$en deckDetail = Translations$learn$main$stats$deckDetail$en._(_root);
	late final Translations$learn$main$stats$attemptDetail$en attemptDetail = Translations$learn$main$stats$attemptDetail$en._(_root);
}

// Path: learn.main.focusArea
class Translations$learn$main$focusArea$en {
	Translations$learn$main$focusArea$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '{category} • {accuracy}%'
	String weakestCategory({required Object category, required Object accuracy}) => '${category} • ${accuracy}%';

	/// en: '{count} wrong or skipped questions from your latest attempt'
	String missedSummary({required Object count}) => '${count} wrong or skipped questions from your latest attempt';

	/// en: 'Needs review'
	String get topMissedLabel => 'Needs review';

	/// en: 'Review wrong & skipped ({count})'
	String retryMissed({required Object count}) => 'Review wrong & skipped (${count})';

	/// en: 'Review latest attempt'
	String get drillTitle => 'Review latest attempt';

	/// en: 'Question {current} of {total}'
	String questionProgress({required Object current, required Object total}) => 'Question ${current} of ${total}';

	/// en: 'Check answer'
	String get checkAnswer => 'Check answer';

	/// en: 'Next question'
	String get nextQuestion => 'Next question';

	/// en: 'Finish review'
	String get finishDrill => 'Finish review';

	/// en: 'Review complete!'
	String get drillCompleteTitle => 'Review complete!';

	/// en: 'You answered {correct} of {total} wrong or skipped questions correctly. This review is not saved.'
	String drillCompleteSummary({required Object correct, required Object total}) => 'You answered ${correct} of ${total} wrong or skipped questions correctly. This review is not saved.';

	/// en: 'Practice again'
	String get tryAgain => 'Practice again';

	/// en: 'Focus area'
	String get title => 'Focus area';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';

	/// en: 'Lowest accuracy: {category} ({accuracy}%). Practice wrong & skipped questions from your latest attempt (not saved).'
	String weakestCategorySummary({required Object category, required Object accuracy}) => 'Lowest accuracy: ${category} (${accuracy}%). Practice wrong & skipped questions from your latest attempt (not saved).';

	/// en: '{count} wrong or skipped questions from your latest attempt. Practice them again—results aren't saved.'
	String missedCountSummary({required Object count}) => '${count} wrong or skipped questions from your latest attempt. Practice them again—results aren\'t saved.';

	/// en: 'Review Wrong & Skipped ({count})'
	String retryMissedAction({required Object count}) => 'Review Wrong & Skipped (${count})';

	/// en: 'Practice only — replays wrong and skipped questions from your latest attempt without saving results.'
	String get reviewDisclaimer => 'Practice only — replays wrong and skipped questions from your latest attempt without saving results.';

	/// en: 'Question {current} of {total}'
	String practiceProgress({required Object current, required Object total}) => 'Question ${current} of ${total}';

	/// en: '{correct}/{total}'
	String practiceScore({required Object correct, required Object total}) => '${correct}/${total}';

	/// en: 'Next question'
	String get nextQuestionAction => 'Next question';

	/// en: 'Remove focus area'
	String get dismissAction => 'Remove focus area';
}

// Path: learn.main.progress
class Translations$learn$main$progress$en {
	Translations$learn$main$progress$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Today's Goal'
	String get todayGoal => 'Today\'s Goal';

	/// en: 'Daily Goal Reached!'
	String get goalCompleted => 'Daily Goal Reached!';

	/// en: '{answered} of {goal} questions answered this day'
	String answeredSummary({required Object answered, required Object goal}) => '${answered} of ${goal} questions answered this day';

	List<String> get weekdays => [
		'Mon',
		'Tue',
		'Wed',
		'Thu',
		'Fri',
		'Sat',
		'Sun',
	];

	/// en: 'Study breakdown'
	String get dayBreakdownTitle => 'Study breakdown';

	/// en: 'Study time'
	String get totalTimeLabel => 'Study time';

	/// en: 'Quiz accuracy'
	String get quizAccuracyLabel => 'Quiz accuracy';

	/// en: 'In progress'
	String get inProgressStatus => 'In progress';

	/// en: 'Open full calendar'
	String get openCalendar => 'Open full calendar';

	/// en: 'Today's goal complete — streak lit!'
	String get goalCompleteStreakLit => 'Today\'s goal complete — streak lit!';

	/// en: '{count} more to ignite today's streak'
	String remainingToIgniteStreak({required Object count}) => '${count} more to ignite today\'s streak';

	/// en: '{count} more to start a streak'
	String remainingToStartStreak({required Object count}) => '${count} more to start a streak';

	/// en: 'Best: {days}d'
	String bestStreak({required Object days}) => 'Best: ${days}d';

	/// en: 'Activity calendar'
	String get calendarTitle => 'Activity calendar';

	/// en: 'Previous month'
	String get previousMonth => 'Previous month';

	/// en: 'Next month'
	String get nextMonth => 'Next month';

	/// en: 'Goal days'
	String get goalDaysLabel => 'Goal days';

	/// en: 'Practiced'
	String get practicedLabel => 'Practiced';

	/// en: 'Best run'
	String get bestRunLabel => 'Best run';

	/// en: 'No completed study sessions on this day.'
	String get noActivityOnDay => 'No completed study sessions on this day.';

	/// en: '{count} cards reviewed'
	String flashcardSessionCount({required Object count}) => '${count} cards reviewed';

	/// en: '{correct}/{total} correct'
	String quizSessionScore({required Object correct, required Object total}) => '${correct}/${total} correct';
}

// Path: learn.main.actions
class Translations$learn$main$actions$en {
	Translations$learn$main$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'View all questions'
	String get viewAllQuestions => 'View all questions';

	/// en: 'Help'
	String get help => 'Help';
}

// Path: learn.main.helpDialog
class Translations$learn$main$helpDialog$en {
	Translations$learn$main$helpDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Help'
	String get title => 'Help';

	/// en: 'This help guide is currently being worked on and will be available in a future update.'
	String get message => 'This help guide is currently being worked on and will be available in a future update.';
}

// Path: learn.main.decks
class Translations$learn$main$decks$en {
	Translations$learn$main$decks$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '{count} due'
	String dueCount({required Object count}) => '${count} due';

	/// en: '(one) {1 Deck} (other) {{n} Decks}'
	String sectionTitle({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 Deck',
		other: '${n} Decks',
	);

	/// en: '(one) {1 question} (other) {{n} questions}'
	String questionCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 question',
		other: '${n} questions',
	);

	late final Translations$learn$main$decks$actions$en actions = Translations$learn$main$decks$actions$en._(_root);
	late final Translations$learn$main$decks$deleteDialog$en deleteDialog = Translations$learn$main$decks$deleteDialog$en._(_root);
}

// Path: learn.main.empty
class Translations$learn$main$empty$en {
	Translations$learn$main$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No decks yet'
	String get title => 'No decks yet';

	/// en: 'Generate a quiz from your scanned documents or import a JSON deck to start practicing.'
	String get subtitle => 'Generate a quiz from your scanned documents or import a JSON deck to start practicing.';

	/// en: 'Create Deck'
	String get cta => 'Create Deck';
}

// Path: learn.deckDetail.cover
class Translations$learn$deckDetail$cover$en {
	Translations$learn$deckDetail$cover$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose icon'
	String get chooseIcon => 'Choose icon';

	/// en: 'Choose image'
	String get chooseImage => 'Choose image';

	/// en: 'Reset to default'
	String get removeImage => 'Reset to default';

	/// en: 'Choose Icon'
	String get iconPickerTitle => 'Choose Icon';

	/// en: 'Search icons...'
	String get searchIconsHint => 'Search icons...';

	/// en: 'No matching icons'
	String get noIconsFound => 'No matching icons';

	late final Translations$learn$deckDetail$cover$categories$en categories = Translations$learn$deckDetail$cover$categories$en._(_root);
}

// Path: learn.deckDetail.modes
class Translations$learn$deckDetail$modes$en {
	Translations$learn$deckDetail$modes$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$learn$deckDetail$modes$quiz$en quiz = Translations$learn$deckDetail$modes$quiz$en._(_root);
	late final Translations$learn$deckDetail$modes$flashcards$en flashcards = Translations$learn$deckDetail$modes$flashcards$en._(_root);
}

// Path: learn.deckEdit.leaveDialog
class Translations$learn$deckEdit$leaveDialog$en {
	Translations$learn$deckEdit$leaveDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Discard changes?'
	String get title => 'Discard changes?';

	/// en: 'Your unsaved edits will be lost if you leave now.'
	String get message => 'Your unsaved edits will be lost if you leave now.';

	/// en: 'Discard'
	String get confirm => 'Discard';
}

// Path: learn.deckEdit.renameSection
class Translations$learn$deckEdit$renameSection$en {
	Translations$learn$deckEdit$renameSection$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Deck Details'
	String get title => 'Deck Details';

	/// en: 'Deck name'
	String get nameLabel => 'Deck name';

	/// en: 'Enter deck name'
	String get nameHint => 'Enter deck name';

	/// en: 'Deck name cannot be empty.'
	String get nameRequired => 'Deck name cannot be empty.';
}

// Path: learn.deckEdit.removeQuestionDialog
class Translations$learn$deckEdit$removeQuestionDialog$en {
	Translations$learn$deckEdit$removeQuestionDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Remove question from deck?'
	String get title => 'Remove question from deck?';

	/// en: 'Remove this question from "{name}"? It will remain in your question bank and any other decks.'
	String message({required Object name}) => 'Remove this question from "${name}"? It will remain in your question bank and any other decks.';

	/// en: 'Remove'
	String get confirm => 'Remove';
}

// Path: learn.deckEdit.questionsSection
class Translations$learn$deckEdit$questionsSection$en {
	Translations$learn$deckEdit$questionsSection$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Questions ({count})'
	String title({required Object count}) => 'Questions (${count})';

	/// en: 'Add question'
	String get addQuestion => 'Add question';

	/// en: 'All questions from your question bank are already in this deck.'
	String get allQuestionsAdded => 'All questions from your question bank are already in this deck.';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';

	/// en: 'No questions in this deck yet. Add at least {min} question to save.'
	String empty({required Object min}) => 'No questions in this deck yet. Add at least ${min} question to save.';
}

// Path: learn.deckEdit.questionDialog
class Translations$learn$deckEdit$questionDialog$en {
	Translations$learn$deckEdit$questionDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choices'
	String get choicesLabel => 'Choices';

	/// en: 'Answer'
	String get answerLabel => 'Answer';

	/// en: 'Blanks'
	String get blanksLabel => 'Blanks';

	/// en: 'In decks'
	String get ownedByLabel => 'In decks';

	/// en: 'Not saved in any deck yet'
	String get notInAnySavedDeck => 'Not saved in any deck yet';

	/// en: 'Remove from deck'
	String get removeFromDeckTooltip => 'Remove from deck';

	/// en: 'Edit question'
	String get editQuestionTooltip => 'Edit question';
}

// Path: learn.deckEdit.addFlow
class Translations$learn$deckEdit$addFlow$en {
	Translations$learn$deckEdit$addFlow$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose Category'
	String get selectCategoryTitle => 'Choose Category';

	/// en: 'Select a category to browse available questions.'
	String get selectCategorySubtitle => 'Select a category to browse available questions.';

	/// en: 'Choose Difficulty'
	String get selectDifficultyTitle => 'Choose Difficulty';

	/// en: 'Select a difficulty level for {category}.'
	String selectDifficultySubtitle({required Object category}) => 'Select a difficulty level for ${category}.';

	/// en: 'Select Question'
	String get selectQuestionTitle => 'Select Question';

	/// en: 'No unadded questions found for this category and difficulty.'
	String get noMatchingQuestions => 'No unadded questions found for this category and difficulty.';

	/// en: 'Confirm'
	String get confirm => 'Confirm';
}

// Path: learn.deckEdit.saveDialog
class Translations$learn$deckEdit$saveDialog$en {
	Translations$learn$deckEdit$saveDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Save changes?'
	String get title => 'Save changes?';

	/// en: 'Save your changes to "{name}"?'
	String message({required Object name}) => 'Save your changes to "${name}"?';
}

// Path: learn.deckEdit.validation
class Translations$learn$deckEdit$validation$en {
	Translations$learn$deckEdit$validation$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {A deck must have at least 1 question before saving or leaving.} (other) {A deck must have at least {n} questions before saving or leaving.}'
	String minimumRequired({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'A deck must have at least 1 question before saving or leaving.',
		other: 'A deck must have at least ${n} questions before saving or leaving.',
	);
}

// Path: learn.generate.source
class Translations$learn$generate$source$en {
	Translations$learn$generate$source$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {1 page selected} (other) {{n} pages selected}'
	String pages({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 page selected',
		other: '${n} pages selected',
	);

	/// en: '(one) {1 page has no transcription yet (will read from image)} (other) {{n} pages have no transcription yet (will read from images)}'
	String untranscribed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 page has no transcription yet (will read from image)',
		other: '${n} pages have no transcription yet (will read from images)',
	);
}

// Path: learn.generate.kinds
class Translations$learn$generate$kinds$en {
	Translations$learn$generate$kinds$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Question types'
	String get label => 'Question types';

	/// en: 'Multiple choice'
	String get multipleChoice => 'Multiple choice';

	/// en: 'True / False'
	String get trueFalse => 'True / False';

	/// en: 'Identification'
	String get identification => 'Identification';

	/// en: 'Fill in the blank'
	String get fillInTheBlank => 'Fill in the blank';
}

// Path: learn.generate.difficulty
class Translations$learn$generate$difficulty$en {
	Translations$learn$generate$difficulty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Difficulty'
	String get label => 'Difficulty';

	/// en: 'Any difficulty'
	String get any => 'Any difficulty';

	/// en: 'Easy'
	String get easy => 'Easy';

	/// en: 'Medium'
	String get medium => 'Medium';

	/// en: 'Hard'
	String get hard => 'Hard';
}

// Path: learn.generate.instructions
class Translations$learn$generate$instructions$en {
	Translations$learn$generate$instructions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Custom instructions (optional)'
	String get label => 'Custom instructions (optional)';

	/// en: 'e.g., Focus on definitions, formulas, or key concepts...'
	String get hint => 'e.g., Focus on definitions, formulas, or key concepts...';
}

// Path: learn.generate.actions
class Translations$learn$generate$actions$en {
	Translations$learn$generate$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create Deck'
	String get generate => 'Create Deck';
}

// Path: learn.generate.errors
class Translations$learn$generate$errors$en {
	Translations$learn$generate$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not queue deck generation. Please try again.'
	String get queue => 'Could not queue deck generation. Please try again.';
}

// Path: learn.create.name
class Translations$learn$create$name$en {
	Translations$learn$create$name$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Name Your Deck'
	String get title => 'Name Your Deck';

	/// en: 'Pick a name now; you can change it later.'
	String get subtitle => 'Pick a name now; you can change it later.';

	/// en: 'Deck name'
	String get label => 'Deck name';

	/// en: 'e.g., Biology midterm'
	String get hint => 'e.g., Biology midterm';

	/// en: 'Suggest another name'
	String get shuffle => 'Suggest another name';

	late final Translations$learn$create$name$errors$en errors = Translations$learn$create$name$errors$en._(_root);
}

// Path: learn.create.quickScan
class Translations$learn$create$quickScan$en {
	Translations$learn$create$quickScan$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan pages'
	String get title => 'Scan pages';

	/// en: 'Saved scans to "{name: String}".'
	String savedToDocuments({required String name}) => 'Saved scans to "${name}".';

	/// en: 'Saved scans to "{name: String}", with issues: {error: String}'
	String savedWithIssues({required String name, required String error}) => 'Saved scans to "${name}", with issues: ${error}';

	/// en: 'Quiz generated, but saving your scans failed.'
	String get saveFailed => 'Quiz generated, but saving your scans failed.';

	/// en: 'Quiz generated, but saving your scans failed: {error: String}'
	String saveFailedWithReason({required String error}) => 'Quiz generated, but saving your scans failed: ${error}';

	/// en: 'Scanned ({count: int}/{max: int})'
	String sectionTitle({required int count, required int max}) => 'Scanned (${count}/${max})';

	/// en: 'No pages scanned yet'
	String get emptyTitle => 'No pages scanned yet';

	/// en: 'Scan up to {max: int} pages to generate quiz questions.'
	String emptySubtitle({required int max}) => 'Scan up to ${max} pages to generate quiz questions.';

	/// en: 'Scan pages'
	String get scanPages => 'Scan pages';

	/// en: 'Scan again'
	String get scanAgain => 'Scan again';

	/// en: 'Limit reached ({max: int}/{max: int})'
	String limitReached({required int max}) => 'Limit reached (${max}/${max})';

	/// en: 'Save documents as well'
	String get saveDocumentsLabel => 'Save documents as well';

	/// en: 'Max {max: int} pages — {dropped: int} extra skipped.'
	String excessPruned({required int max, required int dropped}) => 'Max ${max} pages — ${dropped} extra skipped.';

	/// en: 'Could not open the scanner. Please try again.'
	String get scanFailed => 'Could not open the scanner. Please try again.';
}

// Path: learn.create.methods
class Translations$learn$create$methods$en {
	Translations$learn$create$methods$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$learn$create$methods$scanGenerate$en scanGenerate = Translations$learn$create$methods$scanGenerate$en._(_root);

	/// en: 'Choose Question Source'
	String get title => 'Choose Question Source';

	/// en: 'Choose Source to Add'
	String get appendTitle => 'Choose Source to Add';

	late final Translations$learn$create$methods$generateDocuments$en generateDocuments = Translations$learn$create$methods$generateDocuments$en._(_root);
	late final Translations$learn$create$methods$generateNotes$en generateNotes = Translations$learn$create$methods$generateNotes$en._(_root);
	late final Translations$learn$create$methods$importJson$en importJson = Translations$learn$create$methods$importJson$en._(_root);
	late final Translations$learn$create$methods$selectExisting$en selectExisting = Translations$learn$create$methods$selectExisting$en._(_root);
}

// Path: learn.create.documents
class Translations$learn$create$documents$en {
	Translations$learn$create$documents$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Generate From Documents'
	String get title => 'Generate From Documents';

	/// en: 'Add From Documents'
	String get appendTitle => 'Add From Documents';

	/// en: 'Select whole document groups or specific pages to generate questions from. Documents that have been generated from before already are not included here.'
	String get subtitle => 'Select whole document groups or specific pages to generate questions from. Documents that have been generated from before already are not included here.';
}

// Path: learn.create.notes
class Translations$learn$create$notes$en {
	Translations$learn$create$notes$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Generate From Notes'
	String get title => 'Generate From Notes';

	/// en: 'Add From Notes'
	String get appendTitle => 'Add From Notes';

	/// en: 'Paste or type your study notes to generate questions from.'
	String get subtitle => 'Paste or type your study notes to generate questions from.';
}

// Path: learn.create.generateOptions
class Translations$learn$create$generateOptions$en {
	Translations$learn$create$generateOptions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Generation Options'
	String get title => 'Generation Options';

	/// en: 'Customize question types, difficulty, and extra instructions before queuing.'
	String get subtitle => 'Customize question types, difficulty, and extra instructions before queuing.';
}

// Path: learn.create.importJson
class Translations$learn$create$importJson$en {
	Translations$learn$create$importJson$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Import From JSON'
	String get title => 'Import From JSON';

	/// en: 'Choose a .json file or paste exported quiz JSON to preview and import.'
	String get subtitle => 'Choose a .json file or paste exported quiz JSON to preview and import.';
}

// Path: learn.create.selectExisting
class Translations$learn$create$selectExisting$en {
	Translations$learn$create$selectExisting$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pick Existing Questions'
	String get title => 'Pick Existing Questions';

	/// en: 'Add Existing Questions'
	String get appendTitle => 'Add Existing Questions';

	/// en: 'Select questions from your question bank to include in this deck.'
	String get subtitle => 'Select questions from your question bank to include in this deck.';

	/// en: 'Select questions from your question bank to add to this deck.'
	String get appendSubtitle => 'Select questions from your question bank to add to this deck.';
}

// Path: learn.create.rules
class Translations$learn$create$rules$en {
	Translations$learn$create$rules$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Question rules'
	String get title => 'Question rules';

	/// en: 'Every question needs a prompt.'
	String get prompt => 'Every question needs a prompt.';

	/// en: 'Exactly {n} option must be marked correct.'
	String correctOption({required Object n}) => 'Exactly ${n} option must be marked correct.';

	/// en: 'True/false questions have exactly {n} options.'
	String trueFalse({required Object n}) => 'True/false questions have exactly ${n} options.';

	/// en: 'Multiple-choice questions need at least {n} options.'
	String multipleChoice({required Object n}) => 'Multiple-choice questions need at least ${n} options.';

	/// en: 'Option labels cannot be empty.'
	String get optionLabels => 'Option labels cannot be empty.';
}

// Path: learn.sourcePicker.modes
class Translations$learn$sourcePicker$modes$en {
	Translations$learn$sourcePicker$modes$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Generate'
	String get generate => 'Generate';

	/// en: 'Import'
	String get importJson => 'Import';

	/// en: 'Select'
	String get selectExisting => 'Select';
}

// Path: learn.sourcePicker.tabs
class Translations$learn$sourcePicker$tabs$en {
	Translations$learn$sourcePicker$tabs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Documents'
	String get documents => 'Documents';

	/// en: 'Notes'
	String get notes => 'Notes';
}

// Path: learn.sourcePicker.actions
class Translations$learn$sourcePicker$actions$en {
	Translations$learn$sourcePicker$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Select specific pages'
	String get pickPages => 'Select specific pages';

	/// en: '(one) {Continue with 1 page} (other) {Continue with {n} pages}'
	String continueWithPages({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Continue with 1 page',
		other: 'Continue with ${n} pages',
	);

	/// en: 'Continue'
	String get continueNext => 'Continue';

	/// en: 'Import'
	String get importDeck => 'Import';

	/// en: 'Create Deck'
	String get createDeck => 'Create Deck';

	/// en: '(one) {Create Deck (1 question)} (other) {Create Deck ({n} questions)}'
	String createDeckWithCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Create Deck (1 question)',
		other: 'Create Deck (${n} questions)',
	);

	/// en: 'Add Questions'
	String get addQuestions => 'Add Questions';

	/// en: '(one) {Add 1 question} (other) {Add {n} questions}'
	String addQuestionsWithCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Add 1 question',
		other: 'Add ${n} questions',
	);
}

// Path: learn.sourcePicker.existingSection
class Translations$learn$sourcePicker$existingSection$en {
	Translations$learn$sourcePicker$existingSection$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Deck name (optional)'
	String get deckNameLabel => 'Deck name (optional)';

	/// en: 'e.g., Midterm Review, Key Terms...'
	String get deckNameHint => 'e.g., Midterm Review, Key Terms...';

	/// en: 'Custom Deck'
	String get defaultDeckName => 'Custom Deck';

	/// en: 'Search questions...'
	String get searchHint => 'Search questions...';

	/// en: 'All topics'
	String get allCategories => 'All topics';

	/// en: '(one) {1 selected} (other) {{n} selected}'
	String selectedCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 selected',
		other: '${n} selected',
	);

	/// en: 'Select all'
	String get selectAll => 'Select all';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'No questions in your question bank yet.'
	String get emptyBank => 'No questions in your question bank yet.';

	/// en: 'No questions match your search or filters.'
	String get noMatches => 'No questions match your search or filters.';

	/// en: 'Could not load your questions.'
	String get loadFailed => 'Could not load your questions.';

	/// en: '(one) {Created deck with 1 question} (other) {Created deck with {n} questions}'
	String createdDeck({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Created deck with 1 question',
		other: 'Created deck with ${n} questions',
	);

	/// en: '(one) {Added 1 question to deck} (other) {Added {n} questions to deck}'
	String addedQuestions({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Added 1 question to deck',
		other: 'Added ${n} questions to deck',
	);
}

// Path: learn.sourcePicker.notesInput
class Translations$learn$sourcePicker$notesInput$en {
	Translations$learn$sourcePicker$notesInput$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Study notes'
	String get label => 'Study notes';

	/// en: 'Paste or type notes to generate questions from...'
	String get hint => 'Paste or type notes to generate questions from...';
}

// Path: learn.sourcePicker.importSection
class Translations$learn$sourcePicker$importSection$en {
	Translations$learn$sourcePicker$importSection$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose .json file'
	String get chooseFile => 'Choose .json file';

	/// en: 'Remove file'
	String get removeFile => 'Remove file';

	/// en: 'OR'
	String get orDivider => 'OR';

	/// en: 'Could not read file as UTF-8 JSON.'
	String get invalidFileEncoding => 'Could not read file as UTF-8 JSON.';

	/// en: 'Quiz JSON'
	String get label => 'Quiz JSON';

	/// en: 'Paste exported deck JSON or a list of questions...'
	String get hint => 'Paste exported deck JSON or a list of questions...';

	/// en: 'Paste'
	String get pasteFromClipboard => 'Paste';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Clipboard is empty.'
	String get clipboardEmpty => 'Clipboard is empty.';

	/// en: 'Deck name (optional)'
	String get deckNameLabel => 'Deck name (optional)';

	/// en: 'Imported Deck'
	String get defaultDeckName => 'Imported Deck';

	/// en: '(one) {1 validation error} (other) {{n} validation errors}'
	String invalidJson({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 validation error',
		other: '${n} validation errors',
	);

	/// en: '(one) {1 deck} (other) {{n} decks}'
	String previewDecks({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 deck',
		other: '${n} decks',
	);

	/// en: '(one) {1 question} (other) {{n} questions}'
	String previewQuestions({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 question',
		other: '${n} questions',
	);

	/// en: '(one) {Imported 1 deck ({questions} questions)} (other) {Imported {n} decks ({questions} questions)}'
	String importedDecks({required num n, required Object questions}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Imported 1 deck (${questions} questions)',
		other: 'Imported ${n} decks (${questions} questions)',
	);

	/// en: '(one) {Imported 1 question} (other) {Imported {n} questions}'
	String importedQuestions({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Imported 1 question',
		other: 'Imported ${n} questions',
	);
}

// Path: learn.sourcePicker.empty
class Translations$learn$sourcePicker$empty$en {
	Translations$learn$sourcePicker$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No scanned documents yet'
	String get title => 'No scanned documents yet';

	/// en: 'Scan documents first, or switch to Notes to paste study material.'
	String get subtitle => 'Scan documents first, or switch to Notes to paste study material.';
}

// Path: learn.sourcePicker.errors
class Translations$learn$sourcePicker$errors$en {
	Translations$learn$sourcePicker$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not load your scanned documents.'
	String get loadFailed => 'Could not load your scanned documents.';
}

// Path: learn.questionBank.dialog
class Translations$learn$questionBank$dialog$en {
	Translations$learn$questionBank$dialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Remove from deck...'
	String get removeFromDecks => 'Remove from deck...';

	/// en: 'Delete question'
	String get deleteQuestionTooltip => 'Delete question';

	/// en: 'Edit question'
	String get editQuestionTooltip => 'Edit question';
}

// Path: learn.questionBank.minQuestionsDialog
class Translations$learn$questionBank$minQuestionsDialog$en {
	Translations$learn$questionBank$minQuestionsDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cannot delete yet'
	String get title => 'Cannot delete yet';

	/// en: 'Decks must keep at least {min: int} questions. Deselect questions belonging to these decks first:'
	String message({required int min}) => 'Decks must keep at least ${min} questions. Deselect questions belonging to these decks first:';

	/// en: '{current: int} now · removing {removing: int} · {remaining: int} left (min {min: int})'
	String deckBreakdown({required int current, required int removing, required int remaining, required int min}) => '${current} now · removing ${removing} · ${remaining} left (min ${min})';
}

// Path: learn.questionBank.deleteDialog
class Translations$learn$questionBank$deleteDialog$en {
	Translations$learn$questionBank$deleteDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delete question?'
	String get title => 'Delete question?';

	/// en: 'This question will be permanently deleted and removed from all decks it belongs to. Your study stats and past attempt history will remain safe.'
	String get message => 'This question will be permanently deleted and removed from all decks it belongs to. Your study stats and past attempt history will remain safe.';

	/// en: 'Delete'
	String get confirm => 'Delete';
}

// Path: learn.questionBank.removeFromDecksSheet
class Translations$learn$questionBank$removeFromDecksSheet$en {
	Translations$learn$questionBank$removeFromDecksSheet$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Remove from deck'
	String get title => 'Remove from deck';

	/// en: 'Select the decks to remove this question from. Decks at the minimum question limit cannot be selected.'
	String get subtitle => 'Select the decks to remove this question from. Decks at the minimum question limit cannot be selected.';

	/// en: 'Confirm'
	String get confirm => 'Confirm';
}

// Path: learn.questionBank.deleteSelectedDialog
class Translations$learn$questionBank$deleteSelectedDialog$en {
	Translations$learn$questionBank$deleteSelectedDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Delete {n: int} question?} (other) {Delete {n: int} questions?}'
	String title({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Delete ${n} question?',
		other: 'Delete ${n} questions?',
	);

	/// en: '(one) {This question will be removed from the bank and any decks using it. Past quiz stats stay intact, and this cannot be undone.} (other) {These {n: int} questions will be removed from the bank and any decks using them. Past quiz stats stay intact, and this cannot be undone.}'
	String message({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'This question will be removed from the bank and any decks using it. Past quiz stats stay intact, and this cannot be undone.',
		other: 'These ${n} questions will be removed from the bank and any decks using them. Past quiz stats stay intact, and this cannot be undone.',
	);
}

// Path: learn.questionEdit.validation
class Translations$learn$questionEdit$validation$en {
	Translations$learn$questionEdit$validation$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All choices must have text.'
	String get emptyOption => 'All choices must have text.';

	/// en: 'Select at least one correct answer.'
	String get missingCorrect => 'Select at least one correct answer.';

	/// en: 'Provide at least 2 choices.'
	String get minimumOptions => 'Provide at least 2 choices.';
}

// Path: learn.questionEdit.saveDialog
class Translations$learn$questionEdit$saveDialog$en {
	Translations$learn$questionEdit$saveDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Save question?'
	String get title => 'Save question?';

	/// en: 'Update this question across all decks that use it?'
	String get message => 'Update this question across all decks that use it?';
}

// Path: learn.questionEdit.createSaveDialog
class Translations$learn$questionEdit$createSaveDialog$en {
	Translations$learn$questionEdit$createSaveDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add question?'
	String get title => 'Add question?';

	/// en: 'Add this question to your question bank?'
	String get message => 'Add this question to your question bank?';
}

// Path: learn.flashcards.ratings
class Translations$learn$flashcards$ratings$en {
	Translations$learn$flashcards$ratings$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Try again please!'
	String get again => 'Try again please!';

	/// en: 'Not that good...'
	String get hard => 'Not that good...';

	/// en: 'Good enough'
	String get good => 'Good enough';

	/// en: 'Very well!'
	String get easy => 'Very well!';

	/// en: 'Now'
	String get now => 'Now';
}

// Path: learn.flashcards.ratingTooltips
class Translations$learn$flashcards$ratingTooltips$en {
	Translations$learn$flashcards$ratingTooltips$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Forgot it — practice this card again shortly'
	String get again => 'Forgot it — practice this card again shortly';

	/// en: 'Hard to recall — review again sooner'
	String get hard => 'Hard to recall — review again sooner';

	/// en: 'Recalled after thinking — review at the normal interval'
	String get good => 'Recalled after thinking — review at the normal interval';

	/// en: 'Instant recall — push the next review further out'
	String get easy => 'Instant recall — push the next review further out';
}

// Path: learn.flashcards.caughtUp
class Translations$learn$flashcards$caughtUp$en {
	Translations$learn$flashcards$caughtUp$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'You're all caught up! Next card is due in {nextDue}.'
	String message({required Object nextDue}) => 'You\'re all caught up! Next card is due in ${nextDue}.';

	/// en: 'Study ahead'
	String get studyAhead => 'Study ahead';
}

// Path: learn.flashcards.complete
class Translations$learn$flashcards$complete$en {
	Translations$learn$flashcards$complete$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No more questions for this deck. Would you like to try the quiz now?'
	String get message => 'No more questions for this deck. Would you like to try the quiz now?';

	/// en: 'Try Quiz'
	String get tryQuiz => 'Try Quiz';

	/// en: 'Try again'
	String get tryAgain => 'Try again';
}

// Path: learn.quizSession.resumePrompt
class Translations$learn$quizSession$resumePrompt$en {
	Translations$learn$quizSession$resumePrompt$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Continue your quiz?'
	String get title => 'Continue your quiz?';

	/// en: 'You already answered {answered} of {total} questions in an unfinished session.'
	String description({required Object answered, required Object total}) => 'You already answered ${answered} of ${total} questions in an unfinished session.';

	/// en: 'Continue quiz'
	String get continueAction => 'Continue quiz';

	/// en: 'Start over'
	String get resetAction => 'Start over';
}

// Path: learn.quizSession.retryPrompt
class Translations$learn$quizSession$retryPrompt$en {
	Translations$learn$quizSession$retryPrompt$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Redemption round?'
	String get title => 'Redemption round?';

	/// en: 'You missed or skipped {count} questions. Would you like to shuffle and re-answer them now?'
	String description({required Object count}) => 'You missed or skipped ${count} questions. Would you like to shuffle and re-answer them now?';

	/// en: 'Re-answer ({count})'
	String yesAction({required Object count}) => 'Re-answer (${count})';

	/// en: 'See results'
	String get noAction => 'See results';
}

// Path: learn.quizSession.results
class Translations$learn$quizSession$results$en {
	Translations$learn$quizSession$results$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Summary'
	String get summaryTitle => 'Summary';

	/// en: 'Performance Stats'
	String get performanceStatsTitle => 'Performance Stats';

	/// en: 'Try again'
	String get tryAgain => 'Try again';

	/// en: 'See stats'
	String get seeStats => 'See stats';

	/// en: 'Accuracy'
	String get accuracyTitle => 'Accuracy';

	/// en: 'Correct'
	String get correctLabel => 'Correct';

	/// en: 'Incorrect'
	String get incorrectLabel => 'Incorrect';

	/// en: 'Skipped'
	String get skippedLabel => 'Skipped';

	/// en: 'Best streak'
	String get bestStreakLabel => 'Best streak';

	/// en: 'Time taken'
	String get timeTakenLabel => 'Time taken';

	/// en: 'By category'
	String get byCategoryTitle => 'By category';

	/// en: 'By difficulty'
	String get byDifficultyTitle => 'By difficulty';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';

	late final Translations$learn$quizSession$results$difficulty$en difficulty = Translations$learn$quizSession$results$difficulty$en._(_root);
	late final Translations$learn$quizSession$results$titles$en titles = Translations$learn$quizSession$results$titles$en._(_root);
}

// Path: settings.main.data
class Translations$settings$main$data$en {
	Translations$settings$main$data$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Data & Backup'
	String get section => 'Data & Backup';

	late final Translations$settings$main$data$exportAll$en exportAll = Translations$settings$main$data$exportAll$en._(_root);
}

// Path: settings.main.aiCredentials
class Translations$settings$main$aiCredentials$en {
	Translations$settings$main$aiCredentials$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'AI credentials'
	String get section => 'AI credentials';

	/// en: 'AI API token'
	String get title => 'AI API token';

	/// en: 'Token used for transcription and quiz generation'
	String get description => 'Token used for transcription and quiz generation';

	/// en: 'AI API token'
	String get inputLabel => 'AI API token';

	/// en: 'Using saved token override'
	String get customHelper => 'Using saved token override';

	/// en: 'Using default AI_TOKEN from environment'
	String get envDefaultHelper => 'Using default AI_TOKEN from environment';

	/// en: 'AI API token saved.'
	String get savedSnack => 'AI API token saved.';

	/// en: 'Show token'
	String get showToken => 'Show token';

	/// en: 'Hide token'
	String get hideToken => 'Hide token';

	/// en: 'Undo'
	String get undo => 'Undo';

	/// en: 'Save'
	String get save => 'Save';
}

// Path: settings.main.autoTranscribe
class Translations$settings$main$autoTranscribe$en {
	Translations$settings$main$autoTranscribe$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcription'
	String get section => 'Transcription';

	/// en: 'Auto-transcribe scans'
	String get title => 'Auto-transcribe scans';

	/// en: 'Automatically extract text from newly scanned pages'
	String get description => 'Automatically extract text from newly scanned pages';

	/// en: 'Transcription model'
	String get modelLabel => 'Transcription model';

	/// en: 'Transcription prompt'
	String get promptLabel => 'Transcription prompt';
}

// Path: settings.main.quizGeneration
class Translations$settings$main$quizGeneration$en {
	Translations$settings$main$quizGeneration$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Quiz generation'
	String get section => 'Quiz generation';

	/// en: 'Question count, model, and prompt'
	String get description => 'Question count, model, and prompt';

	/// en: 'Quiz generation model'
	String get modelLabel => 'Quiz generation model';

	/// en: 'Quiz generation prompt'
	String get promptLabel => 'Quiz generation prompt';
}

// Path: settings.main.prompt
class Translations$settings$main$prompt$en {
	Translations$settings$main$prompt$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Read-only'
	String get readonlyHint => 'Read-only';

	/// en: 'Copy prompt'
	String get copy => 'Copy prompt';

	/// en: 'Prompt copied to clipboard.'
	String get copiedSnack => 'Prompt copied to clipboard.';
}

// Path: settings.main.learn
class Translations$settings$main$learn$en {
	Translations$settings$main$learn$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Learn'
	String get section => 'Learn';

	/// en: 'Study & SRS flashcards'
	String get srsSection => 'Study & SRS flashcards';

	/// en: 'Daily goal and spaced-repetition intervals'
	String get srsDescription => 'Daily goal and spaced-repetition intervals';

	late final Translations$settings$main$learn$dailyGoal$en dailyGoal = Translations$settings$main$learn$dailyGoal$en._(_root);
	late final Translations$settings$main$learn$quizQuestionCount$en quizQuestionCount = Translations$settings$main$learn$quizQuestionCount$en._(_root);
	late final Translations$settings$main$learn$srs$en srs = Translations$settings$main$learn$srs$en._(_root);
}

// Path: settings.main.jobs
class Translations$settings$main$jobs$en {
	Translations$settings$main$jobs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Background jobs'
	String get section => 'Background jobs';

	/// en: 'Job queue'
	String get title => 'Job queue';

	/// en: 'View active, failed, and completed background tasks'
	String get description => 'View active, failed, and completed background tasks';
}

// Path: settings.model.actions
class Translations$settings$model$actions$en {
	Translations$settings$model$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Resume'
	String get resume => 'Resume';

	/// en: 'Download'
	String get download => 'Download';
}

// Path: settings.model.wifiOnly
class Translations$settings$model$wifiOnly$en {
	Translations$settings$model$wifiOnly$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Download over Wi-Fi only'
	String get title => 'Download over Wi-Fi only';

	/// en: 'Avoid using mobile data for the large model files'
	String get description => 'Avoid using mobile data for the large model files';
}

// Path: settings.model.status
class Translations$settings$model$status$en {
	Translations$settings$model$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Checking status...'
	String get checking => 'Checking status...';

	/// en: 'Downloaded ({completed}/{total} files)'
	String complete({required Object completed, required Object total}) => 'Downloaded (${completed}/${total} files)';

	/// en: 'Downloading... {percent}% ({completed}/{total})'
	String inProgress({required Object percent, required Object completed, required Object total}) => 'Downloading... ${percent}% (${completed}/${total})';

	/// en: 'Partially downloaded ({percent}% — {completed}/{total} files)'
	String partialOrPaused({required Object percent, required Object completed, required Object total}) => 'Partially downloaded (${percent}% — ${completed}/${total} files)';

	/// en: 'Required for offline handwriting recognition'
	String get notStarted => 'Required for offline handwriting recognition';
}

// Path: settings.learn.dailyGoal
class Translations$settings$learn$dailyGoal$en {
	Translations$settings$learn$dailyGoal$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Daily goal'
	String get title => 'Daily goal';

	/// en: 'Questions to answer each day'
	String get description => 'Questions to answer each day';
}

// Path: settings.learn.quizQuestionCount
class Translations$settings$learn$quizQuestionCount$en {
	Translations$settings$learn$quizQuestionCount$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Questions per generated quiz'
	String get title => 'Questions per generated quiz';

	/// en: 'How many questions are written each time'
	String get description => 'How many questions are written each time';
}

// Path: settings.jobs.filters
class Translations$settings$jobs$filters$en {
	Translations$settings$jobs$filters$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All'
	String get all => 'All';

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Failed'
	String get failed => 'Failed';

	/// en: 'Completed'
	String get completed => 'Completed';
}

// Path: settings.jobs.types
class Translations$settings$jobs$types$en {
	Translations$settings$jobs$types$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Document Transcription'
	String get ocr => 'Document Transcription';

	/// en: 'Quiz Generation'
	String get quizGeneration => 'Quiz Generation';
}

// Path: settings.jobs.status
class Translations$settings$jobs$status$en {
	Translations$settings$jobs$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Waiting in queue'
	String get queued => 'Waiting in queue';

	/// en: 'Retrying (attempt {attempt} of {max})'
	String retrying({required Object attempt, required Object max}) => 'Retrying (attempt ${attempt} of ${max})';

	/// en: 'Running'
	String get running => 'Running';

	/// en: 'Completed'
	String get succeeded => 'Completed';

	/// en: 'Failed'
	String get dead => 'Failed';

	/// en: 'Cancelled'
	String get cancelled => 'Cancelled';
}

// Path: settings.jobs.actions
class Translations$settings$jobs$actions$en {
	Translations$settings$jobs$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Remove'
	String get remove => 'Remove';

	/// en: 'Clear finished'
	String get clearFinished => 'Clear finished';

	/// en: 'Copy error'
	String get copyError => 'Copy error';

	/// en: 'Error copied to clipboard'
	String get copiedError => 'Error copied to clipboard';

	/// en: 'Show details'
	String get showDetails => 'Show details';

	/// en: 'Hide details'
	String get hideDetails => 'Hide details';
}

// Path: settings.jobs.details
class Translations$settings$jobs$details$en {
	Translations$settings$jobs$details$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Error'
	String get errorLabel => 'Error';

	/// en: 'Job ID'
	String get jobId => 'Job ID';

	/// en: 'Type'
	String get type => 'Type';

	/// en: 'Attempts'
	String get attempts => 'Attempts';

	/// en: 'Created'
	String get createdAt => 'Created';

	/// en: 'Updated'
	String get updatedAt => 'Updated';

	/// en: 'Scheduled for'
	String get runAfter => 'Scheduled for';

	/// en: 'Duration'
	String get elapsed => 'Duration';

	/// en: 'Payload'
	String get payload => 'Payload';
}

// Path: settings.jobs.empty
class Translations$settings$jobs$empty$en {
	Translations$settings$jobs$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No jobs here'
	String get title => 'No jobs here';

	/// en: 'Transcription and quiz generation tasks will appear here.'
	String get subtitle => 'Transcription and quiz generation tasks will appear here.';
}

// Path: common.selection.dialogs.delete
class Translations$common$selection$dialogs$delete$en {
	Translations$common$selection$dialogs$delete$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Deleting {n} document} (other) {Deleting {n} documents}'
	String title({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Deleting ${n} document',
		other: 'Deleting ${n} documents',
	);

	/// en: 'Are you sure you want to continue?'
	String get message => 'Are you sure you want to continue?';
}

// Path: docs.add.methods.scan
class Translations$docs$add$methods$scan$en {
	Translations$docs$add$methods$scan$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan'
	String get title => 'Scan';

	/// en: 'Scan pages with the camera to create a group.'
	String get subtitle => 'Scan pages with the camera to create a group.';
}

// Path: docs.add.methods.create
class Translations$docs$add$methods$create$en {
	Translations$docs$add$methods$create$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create'
	String get title => 'Create';

	/// en: 'Start with an empty group and add pages later.'
	String get subtitle => 'Start with an empty group and add pages later.';
}

// Path: docs.add.create.actions
class Translations$docs$add$create$actions$en {
	Translations$docs$add$create$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create'
	String get create => 'Create';
}

// Path: docs.add.create.errors
class Translations$docs$add$create$errors$en {
	Translations$docs$add$create$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Failed to create group.'
	String get failed => 'Failed to create group.';
}

// Path: docs.scan.dialogs.discard
class Translations$docs$scan$dialogs$discard$en {
	Translations$docs$scan$dialogs$discard$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Exiting Document Scanner'
	String get title => 'Exiting Document Scanner';

	/// en: 'Unsaved documents are about to be discarded. Are you sure you want to continue? They will not be saved.'
	String get message => 'Unsaved documents are about to be discarded. Are you sure you want to continue? They will not be saved.';

	late final Translations$docs$scan$dialogs$discard$actions$en actions = Translations$docs$scan$dialogs$discard$actions$en._(_root);
}

// Path: docs.scan.preview.actions
class Translations$docs$scan$preview$actions$en {
	Translations$docs$scan$preview$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan More'
	String get add => 'Scan More';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Show Group ({count: int})'
	String showGroup({required int count}) => 'Show Group (${count})';
}

// Path: docs.scan.preview.tooltips
class Translations$docs$scan$preview$tooltips$en {
	Translations$docs$scan$preview$tooltips$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan more documents.'
	String get add => 'Scan more documents.';

	/// en: 'Delete current document.'
	String get delete => 'Delete current document.';

	/// en: 'Show all documents.'
	String get group => 'Show all documents.';
}

// Path: docs.scan.preview.fields
class Translations$docs$scan$preview$fields$en {
	Translations$docs$scan$preview$fields$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$scan$preview$fields$docName$en docName = Translations$docs$scan$preview$fields$docName$en._(_root);
}

// Path: docs.scan.preview.empty
class Translations$docs$scan$preview$empty$en {
	Translations$docs$scan$preview$empty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scanned Documents'
	String get title => 'Scanned Documents';
}

// Path: docs.scan.preview.bottomSheet
class Translations$docs$scan$preview$bottomSheet$en {
	Translations$docs$scan$preview$bottomSheet$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Group Details'
	String get title => 'Group Details';

	late final Translations$docs$scan$preview$bottomSheet$fields$en fields = Translations$docs$scan$preview$bottomSheet$fields$en._(_root);
}

// Path: docs.scan.save.actions
class Translations$docs$scan$save$actions$en {
	Translations$docs$scan$save$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Proceed to Exit'
	String get back => 'Proceed to Exit';

	/// en: 'Okay'
	String get close => 'Okay';

	/// en: 'Try to Save Again'
	String get retry => 'Try to Save Again';
}

// Path: docs.scan.save.status
class Translations$docs$scan$save$status$en {
	Translations$docs$scan$save$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Preparing to save document...} (other) {Preparing to save documents...}'
	String preparing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Preparing to save document...',
		other: 'Preparing to save documents...',
	);

	/// en: '(one) {Saving document... {current: int} / {total: int}} (other) {Saving documents... {current: int} / {total: int}}'
	String saving({required int total, required int current}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(total,
		one: 'Saving document... ${current} / ${total}',
		other: 'Saving documents... ${current} / ${total}',
	);

	/// en: '(one) {Document saved successfully.} (other) {Documents saved successfully.}'
	String done({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Document saved successfully.',
		other: 'Documents saved successfully.',
	);

	/// en: '(one) {Failed to save document.} (other) {Failed to save documents.}'
	String failed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Failed to save document.',
		other: 'Failed to save documents.',
	);
}

// Path: docs.move.dialogs.confirm
class Translations$docs$move$dialogs$confirm$en {
	Translations$docs$move$dialogs$confirm$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Move to “{group}”?'
	String title({required Object group}) => 'Move to “${group}”?';

	/// en: '(one) {This page and its transcription move to the group. If it was the last page, the old group is deleted.} (other) {These {n} pages and their transcriptions move to the group. If no pages are left, the old group is deleted.}'
	String message({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'This page and its transcription move to the group. If it was the last page, the old group is deleted.',
		other: 'These ${n} pages and their transcriptions move to the group. If no pages are left, the old group is deleted.',
	);
}

// Path: docs.viewer.dialogs.editName
class Translations$docs$viewer$dialogs$editName$en {
	Translations$docs$viewer$dialogs$editName$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit document name'
	String get title => 'Edit document name';

	late final Translations$docs$viewer$dialogs$editName$actions$en actions = Translations$docs$viewer$dialogs$editName$actions$en._(_root);
}

// Path: docs.transcription.illegible.confirm
class Translations$docs$transcription$illegible$confirm$en {
	Translations$docs$transcription$illegible$confirm$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Apply replacement?'
	String get title => 'Apply replacement?';

	/// en: 'Replace [illegible] with "{replacement}"?'
	String message({required Object replacement}) => 'Replace [illegible] with "${replacement}"?';

	late final Translations$docs$transcription$illegible$confirm$actions$en actions = Translations$docs$transcription$illegible$confirm$actions$en._(_root);
}

// Path: docs.transcription.dialogs.transcribeAgain
class Translations$docs$transcription$dialogs$transcribeAgain$en {
	Translations$docs$transcription$dialogs$transcribeAgain$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcribe Again'
	String get title => 'Transcribe Again';

	/// en: 'Are you sure you'd like to reset this transcription and try again?'
	String get message => 'Are you sure you\'d like to reset this transcription and try again?';

	late final Translations$docs$transcription$dialogs$transcribeAgain$actions$en actions = Translations$docs$transcription$dialogs$transcribeAgain$actions$en._(_root);
}

// Path: learn.main.stats.selection
class Translations$learn$main$stats$selection$en {
	Translations$learn$main$stats$selection$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Select'
	String get selectAction => 'Select';

	/// en: 'Select all'
	String get selectAll => 'Select all';

	/// en: 'Unselect all'
	String get unselectAll => 'Unselect all';

	/// en: 'Delete this attempt'
	String get deleteAttemptTooltip => 'Delete this attempt';

	late final Translations$learn$main$stats$selection$deleteDialog$en deleteDialog = Translations$learn$main$stats$selection$deleteDialog$en._(_root);
}

// Path: learn.main.stats.overview
class Translations$learn$main$stats$overview$en {
	Translations$learn$main$stats$overview$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Avg quiz score'
	String get avgScore => 'Avg quiz score';

	/// en: 'Quizzes taken'
	String get quizzesTaken => 'Quizzes taken';

	/// en: 'Consistency'
	String get consistency => 'Consistency';

	/// en: 'Study time'
	String get studyTime => 'Study time';

	/// en: '±{swing}% score swing'
	String swingSubtitle({required Object swing}) => '±${swing}% score swing';

	/// en: 'Take 2+ quizzes'
	String get notEnoughQuizzes => 'Take 2+ quizzes';
}

// Path: learn.main.stats.consistency
class Translations$learn$main$stats$consistency$en {
	Translations$learn$main$stats$consistency$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Very steady'
	String get verySteady => 'Very steady';

	/// en: 'Fairly steady'
	String get fairlySteady => 'Fairly steady';

	/// en: 'Up & down'
	String get upAndDown => 'Up & down';

	/// en: '—'
	String get notEnoughData => '—';
}

// Path: learn.main.stats.trend
class Translations$learn$main$stats$trend$en {
	Translations$learn$main$stats$trend$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recent quiz scores'
	String get title => 'Recent quiz scores';

	/// en: 'Finish at least 2 quizzes to see your score trend.'
	String get notEnoughData => 'Finish at least 2 quizzes to see your score trend.';

	/// en: 'Last {count} quizzes • Up {delta}% vs your average'
	String subtitleTrendingUp({required Object count, required Object delta}) => 'Last ${count} quizzes • Up ${delta}% vs your average';

	/// en: 'Last {count} quizzes • Down {delta}% vs your average'
	String subtitleTrendingDown({required Object count, required Object delta}) => 'Last ${count} quizzes • Down ${delta}% vs your average';

	/// en: 'Last {count} quizzes • Holding steady near your average'
	String subtitleSteady({required Object count}) => 'Last ${count} quizzes • Holding steady near your average';

	/// en: 'Quiz score'
	String get scoreLegend => 'Quiz score';

	/// en: 'Your average ({avg}%)'
	String avgLegend({required Object avg}) => 'Your average (${avg}%)';
}

// Path: learn.main.stats.categories
class Translations$learn$main$stats$categories$en {
	Translations$learn$main$stats$categories$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Strongest topic'
	String get strongestLabel => 'Strongest topic';

	/// en: 'Needs practice'
	String get weakestLabel => 'Needs practice';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';
}

// Path: learn.main.stats.decks
class Translations$learn$main$stats$decks$en {
	Translations$learn$main$stats$decks$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'By deck'
	String get sectionTitle => 'By deck';

	/// en: '(one) {1 quiz} (other) {{n} quizzes}'
	String attemptCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 quiz',
		other: '${n} quizzes',
	);

	/// en: 'Avg score'
	String get avgScoreLabel => 'Avg score';

	/// en: 'Best: {value}%'
	String bestLabel({required Object value}) => 'Best: ${value}%';

	/// en: 'No quizzes yet'
	String get noAttempts => 'No quizzes yet';

	/// en: '{pace}/q'
	String pacePerQuestion({required Object pace}) => '${pace}/q';

	/// en: 'Improving (+{delta}%)'
	String trendImproving({required Object delta}) => 'Improving (+${delta}%)';

	/// en: 'Down {delta}%'
	String trendSlipping({required Object delta}) => 'Down ${delta}%';

	/// en: 'Holding steady'
	String get trendSteady => 'Holding steady';
}

// Path: learn.main.stats.deckDetail
class Translations$learn$main$stats$deckDetail$en {
	Translations$learn$main$stats$deckDetail$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No quizzes for this deck yet'
	String get emptyTitle => 'No quizzes for this deck yet';

	/// en: 'Finish a quiz in this deck to see your score range, topic breakdown, and past attempts.'
	String get emptySubtitle => 'Finish a quiz in this deck to see your score range, topic breakdown, and past attempts.';

	/// en: 'Back'
	String get backAction => 'Back';

	/// en: '(one) {1 quiz • {pace} per question • {totalTime} total} (other) {{n} quizzes • {pace} per question • {totalTime} total}'
	String metaSummary({required num n, required Object pace, required Object totalTime}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 quiz • ${pace} per question • ${totalTime} total',
		other: '${n} quizzes • ${pace} per question • ${totalTime} total',
	);

	late final Translations$learn$main$stats$deckDetail$overview$en overview = Translations$learn$main$stats$deckDetail$overview$en._(_root);
	late final Translations$learn$main$stats$deckDetail$breakdowns$en breakdowns = Translations$learn$main$stats$deckDetail$breakdowns$en._(_root);
	late final Translations$learn$main$stats$deckDetail$history$en history = Translations$learn$main$stats$deckDetail$history$en._(_root);
}

// Path: learn.main.stats.attemptDetail
class Translations$learn$main$stats$attemptDetail$en {
	Translations$learn$main$stats$attemptDetail$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Quiz Summary'
	String get title => 'Quiz Summary';

	/// en: 'Quiz attempt not found'
	String get notFoundTitle => 'Quiz attempt not found';

	/// en: 'This quiz record may have been deleted.'
	String get notFoundSubtitle => 'This quiz record may have been deleted.';

	/// en: 'Back'
	String get backAction => 'Back';

	late final Translations$learn$main$stats$attemptDetail$overview$en overview = Translations$learn$main$stats$attemptDetail$overview$en._(_root);

	/// en: 'Answer breakdown'
	String get breakdownTitle => 'Answer breakdown';

	/// en: 'By topic'
	String get byCategoryTitle => 'By topic';

	/// en: 'By difficulty'
	String get byDifficultyTitle => 'By difficulty';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';

	late final Translations$learn$main$stats$attemptDetail$questions$en questions = Translations$learn$main$stats$attemptDetail$questions$en._(_root);
}

// Path: learn.main.decks.actions
class Translations$learn$main$decks$actions$en {
	Translations$learn$main$decks$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit deck'
	String get edit => 'Edit deck';

	/// en: 'Add more questions'
	String get generateMore => 'Add more questions';
}

// Path: learn.main.decks.deleteDialog
class Translations$learn$main$decks$deleteDialog$en {
	Translations$learn$main$decks$deleteDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delete deck?'
	String get title => 'Delete deck?';

	/// en: 'Delete "{name}"? Your study streak and past attempts will be kept.'
	String message({required Object name}) => 'Delete "${name}"? Your study streak and past attempts will be kept.';
}

// Path: learn.deckDetail.cover.categories
class Translations$learn$deckDetail$cover$categories$en {
	Translations$learn$deckDetail$cover$categories$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All'
	String get all => 'All';

	/// en: 'Study'
	String get study => 'Study';

	/// en: 'Science'
	String get science => 'Science';

	/// en: 'Math'
	String get math => 'Math';

	/// en: 'Bio & Health'
	String get biology => 'Bio & Health';

	/// en: 'Tech'
	String get tech => 'Tech';

	/// en: 'Languages & Law'
	String get humanities => 'Languages & Law';

	/// en: 'Business'
	String get business => 'Business';

	/// en: 'Arts & Life'
	String get arts => 'Arts & Life';
}

// Path: learn.deckDetail.modes.quiz
class Translations$learn$deckDetail$modes$quiz$en {
	Translations$learn$deckDetail$modes$quiz$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Start Quiz'
	String get title => 'Start Quiz';

	/// en: 'Test your recall and keep your streak alive'
	String get subtitle => 'Test your recall and keep your streak alive';
}

// Path: learn.deckDetail.modes.flashcards
class Translations$learn$deckDetail$modes$flashcards$en {
	Translations$learn$deckDetail$modes$flashcards$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Flashcards'
	String get title => 'Flashcards';

	/// en: 'Flip, self-rate, and master tricky cards'
	String get subtitle => 'Flip, self-rate, and master tricky cards';
}

// Path: learn.create.name.errors
class Translations$learn$create$name$errors$en {
	Translations$learn$create$name$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Give your deck a name to continue'
	String get empty => 'Give your deck a name to continue';
}

// Path: learn.create.methods.scanGenerate
class Translations$learn$create$methods$scanGenerate$en {
	Translations$learn$create$methods$scanGenerate$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan & generate'
	String get title => 'Scan & generate';

	/// en: 'Scan pages right now and turn them into questions'
	String get subtitle => 'Scan pages right now and turn them into questions';
}

// Path: learn.create.methods.generateDocuments
class Translations$learn$create$methods$generateDocuments$en {
	Translations$learn$create$methods$generateDocuments$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'From your documents'
	String get title => 'From your documents';

	/// en: 'Generate questions from scanned pages'
	String get subtitle => 'Generate questions from scanned pages';
}

// Path: learn.create.methods.generateNotes
class Translations$learn$create$methods$generateNotes$en {
	Translations$learn$create$methods$generateNotes$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'From your notes'
	String get title => 'From your notes';

	/// en: 'Paste or type notes to generate from'
	String get subtitle => 'Paste or type notes to generate from';
}

// Path: learn.create.methods.importJson
class Translations$learn$create$methods$importJson$en {
	Translations$learn$create$methods$importJson$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Import JSON'
	String get title => 'Import JSON';

	/// en: 'Bring in a deck or questions from a file'
	String get subtitle => 'Bring in a deck or questions from a file';
}

// Path: learn.create.methods.selectExisting
class Translations$learn$create$methods$selectExisting$en {
	Translations$learn$create$methods$selectExisting$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pick existing questions'
	String get title => 'Pick existing questions';

	/// en: 'Build a deck from your question bank'
	String get subtitle => 'Build a deck from your question bank';
}

// Path: learn.quizSession.results.difficulty
class Translations$learn$quizSession$results$difficulty$en {
	Translations$learn$quizSession$results$difficulty$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Easy'
	String get easy => 'Easy';

	/// en: 'Medium'
	String get medium => 'Medium';

	/// en: 'Hard'
	String get hard => 'Hard';
}

// Path: learn.quizSession.results.titles
class Translations$learn$quizSession$results$titles$en {
	Translations$learn$quizSession$results$titles$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	List<String> get amazing => [
		'Amazing!',
		'Unstoppable!',
		'Masterclass performance!',
		'Phenomenal work!',
		'You crushed it!',
		'Near perfection!',
		'Brilliant effort!',
		'Top of the class!',
		'Outstanding focus!',
		'Flawless momentum!',
	];
	List<String> get wellDone => [
		'Well done!',
		'Great job!',
		'Strong finish!',
		'Impressive accuracy!',
		'Solid mastery!',
		'You really know your stuff!',
		'Sharp thinking!',
		'Way to go!',
		'Keep that momentum alive!',
		'Very nicely played!',
	];
	List<String> get reviewMore => [
		'Review for some more.',
		'Good progress, keep going!',
		'You\'re getting the hang of it!',
		'Solid foundation—polish the rest!',
		'More than halfway there!',
		'Nice effort—a quick review will lock it in!',
		'Steady progress!',
		'Almost in the groove!',
		'Good run—revisit the tricky ones!',
		'Promising start, keep practicing!',
	];
	List<String> get getToWork => [
		'Let\'s get to work!',
		'Time to sharpen those concepts!',
		'Warm-up complete—let\'s build on it!',
		'Good practice run, now let\'s level up!',
		'Room to grow—give it another shot!',
		'Half the battle is showing up!',
		'Let\'s turn those misses into wins!',
		'Review the notes and dive back in!',
		'Every attempt makes it stick!',
		'Keep pushing—you\'ve got this!',
	];
	List<String> get uhOh => [
		'Uh oh...',
		'Tough round—time for a quick refresher!',
		'Don\'t sweat it—review and bounce back!',
		'Everyone starts somewhere—let\'s study up!',
		'A tricky set—revisit the material first!',
		'Rough patch, strong comeback ahead!',
		'Take a breather and review your notes!',
		'Shake it off and try again!',
		'More practice needed—you\'ll get there!',
		'Let\'s revisit the basics together!',
	];
}

// Path: settings.main.data.exportAll
class Translations$settings$main$data$exportAll$en {
	Translations$settings$main$data$exportAll$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Export pages & transcriptions'
	String get title => 'Export pages & transcriptions';

	/// en: 'Download a ZIP archive of all scanned pages and their transcriptions'
	String get description => 'Download a ZIP archive of all scanned pages and their transcriptions';

	/// en: 'Nothing to export yet'
	String get empty => 'Nothing to export yet';
}

// Path: settings.main.learn.dailyGoal
class Translations$settings$main$learn$dailyGoal$en {
	Translations$settings$main$learn$dailyGoal$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Daily question goal'
	String get title => 'Daily question goal';

	/// en: 'Target questions answered per day'
	String get description => 'Target questions answered per day';
}

// Path: settings.main.learn.quizQuestionCount
class Translations$settings$main$learn$quizQuestionCount$en {
	Translations$settings$main$learn$quizQuestionCount$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Questions per quiz'
	String get title => 'Questions per quiz';

	/// en: 'Default number of questions generated per session'
	String get description => 'Default number of questions generated per session';
}

// Path: settings.main.learn.srs
class Translations$settings$main$learn$srs$en {
	Translations$settings$main$learn$srs$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Spaced repetition (SRS)'
	String get section => 'Spaced repetition (SRS)';

	/// en: 'Schedules flashcard reviews at expanding intervals right before you are likely to forget them. Confirming any change immediately recalculates ease factors, intervals, and due dates across all existing cards.'
	String get overview => 'Schedules flashcard reviews at expanding intervals right before you are likely to forget them. Confirming any change immediately recalculates ease factors, intervals, and due dates across all existing cards.';

	/// en: 'Update all flashcards now?'
	String get confirmTitle => 'Update all flashcards now?';

	/// en: 'This will immediately recalculate ease factors, intervals, and due dates for all existing flashcards in the database.'
	String get confirmMessage => 'This will immediately recalculate ease factors, intervals, and due dates for all existing flashcards in the database.';

	/// en: 'Update live'
	String get confirmAction => 'Update live';

	/// en: 'Updated {count} flashcards in database.'
	String liveUpdatedSnack({required Object count}) => 'Updated ${count} flashcards in database.';

	late final Translations$settings$main$learn$srs$startingEase$en startingEase = Translations$settings$main$learn$srs$startingEase$en._(_root);
	late final Translations$settings$main$learn$srs$graduatingInterval$en graduatingInterval = Translations$settings$main$learn$srs$graduatingInterval$en._(_root);
	late final Translations$settings$main$learn$srs$intervalModifier$en intervalModifier = Translations$settings$main$learn$srs$intervalModifier$en._(_root);
	late final Translations$settings$main$learn$srs$maxInterval$en maxInterval = Translations$settings$main$learn$srs$maxInterval$en._(_root);
}

// Path: docs.scan.dialogs.discard.actions
class Translations$docs$scan$dialogs$discard$actions$en {
	Translations$docs$scan$dialogs$discard$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Exit & Discard'
	String get confirm => 'Exit & Discard';
}

// Path: docs.scan.preview.fields.docName
class Translations$docs$scan$preview$fields$docName$en {
	Translations$docs$scan$preview$fields$docName$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Document Name'
	String get label => 'Document Name';

	/// en: 'Enter Document Name'
	String get placeholder => 'Enter Document Name';

	late final Translations$docs$scan$preview$fields$docName$errors$en errors = Translations$docs$scan$preview$fields$docName$errors$en._(_root);
}

// Path: docs.scan.preview.bottomSheet.fields
class Translations$docs$scan$preview$bottomSheet$fields$en {
	Translations$docs$scan$preview$bottomSheet$fields$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$docs$scan$preview$bottomSheet$fields$groupName$en groupName = Translations$docs$scan$preview$bottomSheet$fields$groupName$en._(_root);
}

// Path: docs.viewer.dialogs.editName.actions
class Translations$docs$viewer$dialogs$editName$actions$en {
	Translations$docs$viewer$dialogs$editName$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Save'
	String get save => _root.common.actions.save;

	/// en: 'Cancel'
	String get cancel => _root.common.actions.cancel;
}

// Path: docs.transcription.illegible.confirm.actions
class Translations$docs$transcription$illegible$confirm$actions$en {
	Translations$docs$transcription$illegible$confirm$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Apply'
	String get confirm => 'Apply';

	/// en: 'Cancel'
	String get cancel => 'Cancel';
}

// Path: docs.transcription.dialogs.transcribeAgain.actions
class Translations$docs$transcription$dialogs$transcribeAgain$actions$en {
	Translations$docs$transcription$dialogs$transcribeAgain$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Confirm'
	String get confirm => _root.common.actions.confirm;

	/// en: 'Cancel'
	String get cancel => _root.common.actions.cancel;
}

// Path: learn.main.stats.selection.deleteDialog
class Translations$learn$main$stats$selection$deleteDialog$en {
	Translations$learn$main$stats$selection$deleteDialog$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Delete {n: int} attempt?} (other) {Delete {n: int} attempts?}'
	String title({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Delete ${n} attempt?',
		other: 'Delete ${n} attempts?',
	);

	/// en: '(one) {This attempt cannot be recovered and might affect your overall performance reviews.} (other) {These attempts cannot be recovered and might affect your overall performance reviews.}'
	String attemptsMessage({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'This attempt cannot be recovered and might affect your overall performance reviews.',
		other: 'These attempts cannot be recovered and might affect your overall performance reviews.',
	);

	/// en: '(one) {All quiz attempts for this deck cannot be recovered and might affect your overall performance reviews.} (other) {All quiz attempts for these {n: int} decks cannot be recovered and might affect your overall performance reviews.}'
	String decksMessage({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'All quiz attempts for this deck cannot be recovered and might affect your overall performance reviews.',
		other: 'All quiz attempts for these ${n} decks cannot be recovered and might affect your overall performance reviews.',
	);
}

// Path: learn.main.stats.deckDetail.overview
class Translations$learn$main$stats$deckDetail$overview$en {
	Translations$learn$main$stats$deckDetail$overview$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Highest'
	String get highest => 'Highest';

	/// en: 'Lowest'
	String get lowest => 'Lowest';

	/// en: 'Up {delta}% from 1st quiz'
	String upFromFirst({required Object delta}) => 'Up ${delta}% from 1st quiz';

	/// en: 'Down {delta}% from 1st quiz'
	String downFromFirst({required Object delta}) => 'Down ${delta}% from 1st quiz';

	/// en: 'Same as 1st quiz'
	String get sameAsFirst => 'Same as 1st quiz';

	/// en: '1st quiz'
	String get firstQuiz => '1st quiz';
}

// Path: learn.main.stats.deckDetail.breakdowns
class Translations$learn$main$stats$deckDetail$breakdowns$en {
	Translations$learn$main$stats$deckDetail$breakdowns$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'By topic'
	String get byCategoryTitle => 'By topic';

	/// en: 'By difficulty'
	String get byDifficultyTitle => 'By difficulty';

	/// en: 'Uncategorized'
	String get uncategorized => 'Uncategorized';
}

// Path: learn.main.stats.deckDetail.history
class Translations$learn$main$stats$deckDetail$history$en {
	Translations$learn$main$stats$deckDetail$history$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Past quizzes'
	String get sectionTitle => 'Past quizzes';

	/// en: '{correct} of {total} right'
	String scoreLine({required Object correct, required Object total}) => '${correct} of ${total} right';

	/// en: '{count} skipped'
	String skippedCount({required Object count}) => '${count} skipped';

	/// en: 'Best'
	String get bestBadge => 'Best';

	/// en: '+{delta}% vs avg'
	String deltaAbove({required Object delta}) => '+${delta}% vs avg';

	/// en: '{delta}% vs avg'
	String deltaBelow({required Object delta}) => '${delta}% vs avg';

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'Yesterday'
	String get yesterday => 'Yesterday';

	/// en: 'Attempt #{n}'
	String attemptNumber({required Object n}) => 'Attempt #${n}';

	/// en: 'On avg'
	String get deltaSame => 'On avg';

	/// en: 'Faster -{delta}s/q'
	String paceFaster({required Object delta}) => 'Faster -${delta}s/q';

	/// en: 'Slower +{delta}s/q'
	String paceSlower({required Object delta}) => 'Slower +${delta}s/q';

	/// en: 'New best'
	String get newBestBadge => 'New best';

	List<String> get months => [
		'Jan',
		'Feb',
		'Mar',
		'Apr',
		'May',
		'Jun',
		'Jul',
		'Aug',
		'Sep',
		'Oct',
		'Nov',
		'Dec',
	];
}

// Path: learn.main.stats.attemptDetail.overview
class Translations$learn$main$stats$attemptDetail$overview$en {
	Translations$learn$main$stats$attemptDetail$overview$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Score'
	String get score => 'Score';

	/// en: '{correct} of {total} right'
	String scoreSubtitle({required Object correct, required Object total}) => '${correct} of ${total} right';

	/// en: 'Time taken'
	String get timeTaken => 'Time taken';

	/// en: '{pace} per question'
	String paceSubtitle({required Object pace}) => '${pace} per question';

	/// en: 'Best streak'
	String get bestStreak => 'Best streak';

	/// en: '(one) {1 in a row} (other) {{n} in a row}'
	String streakSubtitle({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 in a row',
		other: '${n} in a row',
	);

	/// en: 'Vs deck avg'
	String get vsDeckAvg => 'Vs deck avg';

	/// en: '+{delta}% above'
	String aboveDeckAvg({required Object delta}) => '+${delta}% above';

	/// en: '{delta}% below'
	String belowDeckAvg({required Object delta}) => '${delta}% below';

	/// en: 'Right on avg'
	String get sameAsDeckAvg => 'Right on avg';

	/// en: 'Deck avg: {avg}%'
	String deckAvgSubtitle({required Object avg}) => 'Deck avg: ${avg}%';

	/// en: '1st quiz'
	String get onlyAttemptValue => '1st quiz';

	/// en: 'No prior quizzes'
	String get onlyAttemptSubtitle => 'No prior quizzes';

	/// en: '—'
	String get deletedDeckValue => '—';

	/// en: 'Deck deleted'
	String get deletedDeckSubtitle => 'Deck deleted';
}

// Path: learn.main.stats.attemptDetail.questions
class Translations$learn$main$stats$attemptDetail$questions$en {
	Translations$learn$main$stats$attemptDetail$questions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Questions ({count})'
	String sectionTitle({required Object count}) => 'Questions (${count})';

	/// en: 'Q{n}'
	String questionNumber({required Object n}) => 'Q${n}';

	/// en: 'This question was deleted from your question bank.'
	String get deletedQuestion => 'This question was deleted from your question bank.';

	/// en: 'Right'
	String get outcomeCorrect => 'Right';

	/// en: 'Wrong'
	String get outcomeIncorrect => 'Wrong';

	/// en: 'Skipped'
	String get outcomeSkipped => 'Skipped';

	/// en: 'Your choice'
	String get yourChoiceBadge => 'Your choice';

	/// en: 'Correct answer'
	String get correctAnswerBadge => 'Correct answer';

	/// en: 'Explanation'
	String get explanationLabel => 'Explanation';
}

// Path: settings.main.learn.srs.startingEase
class Translations$settings$main$learn$srs$startingEase$en {
	Translations$settings$main$learn$srs$startingEase$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Starting ease factor'
	String get title => 'Starting ease factor';

	/// en: 'Controls how quickly review intervals grow after a 'Good' rating (130%–300%). Higher values space reviews further apart; lower values repeat cards more often.'
	String get description => 'Controls how quickly review intervals grow after a \'Good\' rating (130%–300%). Higher values space reviews further apart; lower values repeat cards more often.';
}

// Path: settings.main.learn.srs.graduatingInterval
class Translations$settings$main$learn$srs$graduatingInterval$en {
	Translations$settings$main$learn$srs$graduatingInterval$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Graduating interval'
	String get title => 'Graduating interval';

	/// en: 'Number of days until a newly learned card returns for its first review after completing its initial learning steps.'
	String get description => 'Number of days until a newly learned card returns for its first review after completing its initial learning steps.';
}

// Path: settings.main.learn.srs.intervalModifier
class Translations$settings$main$learn$srs$intervalModifier$en {
	Translations$settings$main$learn$srs$intervalModifier$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Interval modifier'
	String get title => 'Interval modifier';

	/// en: 'Global percentage multiplier applied to every review interval. Values below 100% increase review frequency; values above 100% reduce workload.'
	String get description => 'Global percentage multiplier applied to every review interval. Values below 100% increase review frequency; values above 100% reduce workload.';
}

// Path: settings.main.learn.srs.maxInterval
class Translations$settings$main$learn$srs$maxInterval$en {
	Translations$settings$main$learn$srs$maxInterval$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Maximum interval'
	String get title => 'Maximum interval';

	/// en: 'Caps the maximum number of days a card can wait between reviews so mature cards still resurface periodically.'
	String get description => 'Caps the maximum number of days a card can wait between reviews so mature cards still resurface periodically.';
}

// Path: docs.scan.preview.fields.docName.errors
class Translations$docs$scan$preview$fields$docName$errors$en {
	Translations$docs$scan$preview$fields$docName$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Document name cannot be empty.'
	String get empty => 'Document name cannot be empty.';
}

// Path: docs.scan.preview.bottomSheet.fields.groupName
class Translations$docs$scan$preview$bottomSheet$fields$groupName$en {
	Translations$docs$scan$preview$bottomSheet$fields$groupName$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Group Name'
	String get label => 'Group Name';

	/// en: 'Enter Group Name'
	String get placeholder => 'Enter Group Name';

	late final Translations$docs$scan$preview$bottomSheet$fields$groupName$errors$en errors = Translations$docs$scan$preview$bottomSheet$fields$groupName$errors$en._(_root);
}

// Path: docs.scan.preview.bottomSheet.fields.groupName.errors
class Translations$docs$scan$preview$bottomSheet$fields$groupName$errors$en {
	Translations$docs$scan$preview$bottomSheet$fields$groupName$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Group name cannot be empty.'
	String get empty => 'Group name cannot be empty.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.title' => 'My Reviewer',
			'common.navigation.docs' => 'Documents',
			'common.navigation.learn' => 'Learn',
			'common.navigation.settings' => 'Settings',
			'common.actions.confirm' => 'Confirm',
			'common.actions.cancel' => 'Cancel',
			'common.actions.retry' => 'Try again',
			'common.actions.close' => 'Close',
			'common.actions.proceed' => 'Proceed',
			'common.actions.done' => 'Done',
			'common.actions.hide' => 'Hide',
			'common.actions.keep' => 'Keep',
			'common.actions.delete' => 'Delete',
			'common.actions.copied' => 'Copied to clipboard',
			'common.actions.copy' => 'Copy',
			'common.actions.save' => 'Save',
			'common.actions.undo' => 'Undo',
			'common.actions.redo' => 'Redo',
			'common.actions.discard' => 'Discard',
			'common.export.actions.download' => 'Download',
			'common.export.actions.saveToGallery' => 'Save to gallery',
			'common.export.actions.copy' => 'Copy text',
			'common.export.actions.share' => 'Share via...',
			'common.export.saved' => ({required Object fileName}) => 'Saved ${fileName}',
			'common.export.savedToGallery' => ({required Object fileName}) => 'Saved ${fileName} to gallery',
			'common.export.failedToSave' => ({required Object error}) => 'Failed to save: ${error}',
			'common.export.failedToShare' => ({required Object error}) => 'Failed to share: ${error}',
			'common.status.success' => 'Successful operation',
			'common.status.failed' => 'Something went wrong',
			'common.status.preparing' => 'Preparing... please wait',
			'common.status.finishing' => 'Finishing up...',
			'common.status.processing' => ({required int count, required int total}) => 'Processing... ${count} / ${total}',
			'common.status.loading' => 'Loading...',
			'common.selection.tooltips.close' => 'Cancel selection',
			'common.selection.tooltips.deleteInactive' => 'Select items to delete.',
			'common.selection.tooltips.deleteActive' => 'Delete selected items.',
			'common.selection.tooltips.selectAll' => 'Select all items.',
			'common.selection.tooltips.deselectAll' => 'Deselect all items.',
			'common.selection.tooltips.move' => 'Move selected',
			'common.selection.semantics.select' => 'Select this tile',
			'common.selection.semantics.deselect' => 'Deselect this tile',
			'common.selection.semantics.startSelecting' => 'You have entered selection mode. This tile has been selected. Please select or deselect other tiles.',
			'common.selection.status.selected' => ({required int count, required int total}) => '${count} / ${total} selected',
			'common.selection.dialogs.delete.title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Deleting ${n} document', other: 'Deleting ${n} documents', ), 
			'common.selection.dialogs.delete.message' => 'Are you sure you want to continue?',
			'docs.main.title' => _root.common.navigation.docs,
			'docs.main.actions.scan' => 'Scan a document',
			'docs.main.actions.addGroup' => 'Add Group',
			'docs.main.status.documentCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No documents', one: '${n} document', other: '${n} documents', ), 
			'docs.main.empty.message' => 'No documents found. Tap the button below to scan a document.',
			'docs.main.errors.snapshot' => ({required Object error}) => 'Snapshot error: ${error}',
			'docs.add.title' => 'Add Group',
			'docs.add.subtitle' => 'Choose how you want to start this group.',
			'docs.add.methods.scan.title' => 'Scan',
			'docs.add.methods.scan.subtitle' => 'Scan pages with the camera to create a group.',
			'docs.add.methods.create.title' => 'Create',
			'docs.add.methods.create.subtitle' => 'Start with an empty group and add pages later.',
			'docs.add.create.title' => 'Create Group',
			'docs.add.create.subtitle' => 'Give your new group a name. You can scan or move pages into it later.',
			'docs.add.create.actions.create' => 'Create',
			'docs.add.create.errors.failed' => 'Failed to create group.',
			'docs.detail.actions.edit' => 'Edit Group',
			'docs.detail.tooltips.edit' => 'Edit this document group',
			'docs.detail.empty.message' => 'No documents found in this group.',
			'docs.scan.title' => 'Scan Document',
			'docs.scan.empty.message' => 'No documents captured.',
			'docs.scan.empty.action' => 'Scan new documents',
			'docs.scan.dialogs.discard.title' => 'Exiting Document Scanner',
			'docs.scan.dialogs.discard.message' => 'Unsaved documents are about to be discarded. Are you sure you want to continue? They will not be saved.',
			'docs.scan.dialogs.discard.actions.confirm' => 'Exit & Discard',
			'docs.scan.preview.title' => ({required int current, required int total}) => '${current} / ${total}',
			'docs.scan.preview.actions.add' => 'Scan More',
			'docs.scan.preview.actions.save' => 'Save',
			'docs.scan.preview.actions.showGroup' => ({required int count}) => 'Show Group (${count})',
			'docs.scan.preview.tooltips.add' => 'Scan more documents.',
			'docs.scan.preview.tooltips.delete' => 'Delete current document.',
			'docs.scan.preview.tooltips.group' => 'Show all documents.',
			'docs.scan.preview.fields.docName.label' => 'Document Name',
			'docs.scan.preview.fields.docName.placeholder' => 'Enter Document Name',
			'docs.scan.preview.fields.docName.errors.empty' => 'Document name cannot be empty.',
			'docs.scan.preview.empty.title' => 'Scanned Documents',
			'docs.scan.preview.bottomSheet.title' => 'Group Details',
			'docs.scan.preview.bottomSheet.fields.groupName.label' => 'Group Name',
			'docs.scan.preview.bottomSheet.fields.groupName.placeholder' => 'Enter Group Name',
			'docs.scan.preview.bottomSheet.fields.groupName.errors.empty' => 'Group name cannot be empty.',
			'docs.scan.save.actions.back' => 'Proceed to Exit',
			'docs.scan.save.actions.close' => 'Okay',
			'docs.scan.save.actions.retry' => 'Try to Save Again',
			'docs.scan.save.status.preparing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Preparing to save document...', other: 'Preparing to save documents...', ), 
			'docs.scan.save.status.saving' => ({required int total, required int current}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(total, one: 'Saving document... ${current} / ${total}', other: 'Saving documents... ${current} / ${total}', ), 
			'docs.scan.save.status.done' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Document saved successfully.', other: 'Documents saved successfully.', ), 
			'docs.scan.save.status.failed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Failed to save document.', other: 'Failed to save documents.', ), 
			'docs.move.tooltips.page' => 'Move',
			'docs.move.sheet.title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Move page to…', other: 'Move ${n} pages to…', ), 
			'docs.move.sheet.empty' => 'There are no other groups to move to.',
			'docs.move.errors.transcribing' => 'A selected page is being transcribed. Try again when it finishes.',
			'docs.move.dialogs.confirm.title' => ({required Object group}) => 'Move to “${group}”?',
			'docs.move.dialogs.confirm.message' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'This page and its transcription move to the group. If it was the last page, the old group is deleted.', other: 'These ${n} pages and their transcriptions move to the group. If no pages are left, the old group is deleted.', ), 
			'docs.viewer.actions.edit' => 'Edit',
			'docs.viewer.actions.details' => 'Details',
			'docs.viewer.actions.more' => 'More',
			'docs.viewer.dialogs.editName.title' => 'Edit document name',
			'docs.viewer.dialogs.editName.actions.save' => _root.common.actions.save,
			'docs.viewer.dialogs.editName.actions.cancel' => _root.common.actions.cancel,
			'docs.viewer.details.noTranscription' => 'Has no transcriptions',
			'docs.viewer.details.resuming' => 'Resuming transcription...',
			'docs.viewer.details.readTime' => ({required Object duration}) => '~${duration} read',
			'docs.viewer.details.transcribeTime' => ({required Object duration}) => 'Transcribed in ${duration}',
			'docs.viewer.details.path' => ({required Object path}) => 'Path: ${path}',
			'docs.viewer.details.transcriptionPath' => ({required Object path}) => 'Transcription path: ${path}',
			'docs.transcription.exportFallbackTitle' => 'Transcription',
			'docs.transcription.illegible.title' => 'Unclear word',
			'docs.transcription.illegible.inputHint' => 'Type what it says',
			'docs.transcription.illegible.apply' => 'Apply',
			'docs.transcription.illegible.keep' => 'Keep as is',
			'docs.transcription.illegible.suggestionsLoading' => 'Looking for suggestions…',
			'docs.transcription.illegible.suggestionsNone' => 'No suggestions found.',
			'docs.transcription.illegible.emptyError' => 'Please enter a replacement',
			'docs.transcription.illegible.confirm.title' => 'Apply replacement?',
			'docs.transcription.illegible.confirm.message' => ({required Object replacement}) => 'Replace [illegible] with "${replacement}"?',
			'docs.transcription.illegible.confirm.actions.confirm' => 'Apply',
			'docs.transcription.illegible.confirm.actions.cancel' => 'Cancel',
			'docs.transcription.actions.view' => 'Transcription',
			'docs.transcription.actions.viewImage' => 'Image',
			'docs.transcription.actions.retranscribe' => 'Re-transcribe page',
			'docs.transcription.actions.start' => 'Add to Queue',
			'docs.transcription.actions.goToQueue' => 'Go to Queue',
			'docs.transcription.actions.retry' => 'Retry Transcription',
			'docs.transcription.actions.export' => 'Share',
			'docs.transcription.actions.readingMode' => 'Reading mode',
			'docs.transcription.actions.exitReadingMode' => 'Exit reading mode',
			'docs.transcription.actions.transcribeAgain' => 'Transcribe',
			'docs.transcription.status.queued' => 'Waiting in transcription queue...',
			'docs.transcription.status.queuedAtPosition' => ({required int position}) => 'Waiting in queue (#${position})',
			'docs.transcription.status.queuedDescription' => 'This page will be transcribed automatically when it reaches the front of the queue.',
			'docs.transcription.status.streaming' => 'Transcribing page...',
			'docs.transcription.status.warmingUp' => 'Preparing on-device OCR model...',
			'docs.transcription.status.partialPreview' => 'Partial transcription so far',
			'docs.transcription.status.retrying' => 'Retrying the transcription...',
			'docs.transcription.status.retryAttempt' => ({required Object attempt, required Object max}) => 'Retry ${attempt} of ${max}',
			'docs.transcription.status.retryAttemptBody' => ({required Object attempt, required Object max}) => 'Will retry as soon as possible after the timer. Retry ${attempt} of ${max}',
			'docs.transcription.status.cancelled' => 'Transcription cancelled',
			'docs.transcription.dialogs.transcribeAgain.title' => 'Transcribe Again',
			'docs.transcription.dialogs.transcribeAgain.message' => 'Are you sure you\'d like to reset this transcription and try again?',
			'docs.transcription.dialogs.transcribeAgain.actions.confirm' => _root.common.actions.confirm,
			'docs.transcription.dialogs.transcribeAgain.actions.cancel' => _root.common.actions.cancel,
			'docs.transcription.empty.title' => 'No Transcription Yet',
			'docs.transcription.empty.message' => 'Transcribe this scanned page offline to view it as text.',
			'docs.transcription.errors.failedTitle' => 'Transcription Failed',
			'docs.transcription.errors.failedToLoadView' => 'Failed to load this transcription.',
			'docs.transcription.stats.wordCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} word', other: '${n} words', ), 
			'docs.transcription.stats.readTime' => ({required int seconds}) => '~${seconds}s read',
			'docs.transcription.stats.transcribeTime' => ({required int seconds}) => 'Transcribed in ${seconds}s',
			'jobs.transcription.title' => 'Transcribing documents',
			'jobs.transcription.message' => 'Turning scanned documents into readable text.',
			'learn.main.title' => _root.common.navigation.learn,
			'learn.main.stats.title' => 'Quiz Stats',
			'learn.main.stats.emptyTitle' => 'No quiz stats yet',
			'learn.main.stats.emptySubtitle' => 'Finish at least one quiz to see your average score, consistency, and progress by deck.',
			'learn.main.stats.backToLearn' => 'Back to Learn',
			'learn.main.stats.deletedDeck' => 'Deleted deck',
			'learn.main.stats.selection.selectAction' => 'Select',
			'learn.main.stats.selection.selectAll' => 'Select all',
			'learn.main.stats.selection.unselectAll' => 'Unselect all',
			'learn.main.stats.selection.deleteAttemptTooltip' => 'Delete this attempt',
			'learn.main.stats.selection.deleteDialog.title' => ({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Delete ${n} attempt?', other: 'Delete ${n} attempts?', ), 
			'learn.main.stats.selection.deleteDialog.attemptsMessage' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'This attempt cannot be recovered and might affect your overall performance reviews.', other: 'These attempts cannot be recovered and might affect your overall performance reviews.', ), 
			'learn.main.stats.selection.deleteDialog.decksMessage' => ({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'All quiz attempts for this deck cannot be recovered and might affect your overall performance reviews.', other: 'All quiz attempts for these ${n} decks cannot be recovered and might affect your overall performance reviews.', ), 
			'learn.main.stats.overview.avgScore' => 'Avg quiz score',
			'learn.main.stats.overview.quizzesTaken' => 'Quizzes taken',
			'learn.main.stats.overview.consistency' => 'Consistency',
			'learn.main.stats.overview.studyTime' => 'Study time',
			'learn.main.stats.overview.swingSubtitle' => ({required Object swing}) => '±${swing}% score swing',
			'learn.main.stats.overview.notEnoughQuizzes' => 'Take 2+ quizzes',
			'learn.main.stats.consistency.verySteady' => 'Very steady',
			'learn.main.stats.consistency.fairlySteady' => 'Fairly steady',
			'learn.main.stats.consistency.upAndDown' => 'Up & down',
			'learn.main.stats.consistency.notEnoughData' => '—',
			'learn.main.stats.trend.title' => 'Recent quiz scores',
			'learn.main.stats.trend.notEnoughData' => 'Finish at least 2 quizzes to see your score trend.',
			'learn.main.stats.trend.subtitleTrendingUp' => ({required Object count, required Object delta}) => 'Last ${count} quizzes • Up ${delta}% vs your average',
			'learn.main.stats.trend.subtitleTrendingDown' => ({required Object count, required Object delta}) => 'Last ${count} quizzes • Down ${delta}% vs your average',
			'learn.main.stats.trend.subtitleSteady' => ({required Object count}) => 'Last ${count} quizzes • Holding steady near your average',
			'learn.main.stats.trend.scoreLegend' => 'Quiz score',
			'learn.main.stats.trend.avgLegend' => ({required Object avg}) => 'Your average (${avg}%)',
			'learn.main.stats.categories.strongestLabel' => 'Strongest topic',
			'learn.main.stats.categories.weakestLabel' => 'Needs practice',
			'learn.main.stats.categories.uncategorized' => 'Uncategorized',
			'learn.main.stats.decks.sectionTitle' => 'By deck',
			'learn.main.stats.decks.attemptCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 quiz', other: '${n} quizzes', ), 
			'learn.main.stats.decks.avgScoreLabel' => 'Avg score',
			'learn.main.stats.decks.bestLabel' => ({required Object value}) => 'Best: ${value}%',
			'learn.main.stats.decks.noAttempts' => 'No quizzes yet',
			'learn.main.stats.decks.pacePerQuestion' => ({required Object pace}) => '${pace}/q',
			'learn.main.stats.decks.trendImproving' => ({required Object delta}) => 'Improving (+${delta}%)',
			'learn.main.stats.decks.trendSlipping' => ({required Object delta}) => 'Down ${delta}%',
			'learn.main.stats.decks.trendSteady' => 'Holding steady',
			'learn.main.stats.deckDetail.emptyTitle' => 'No quizzes for this deck yet',
			'learn.main.stats.deckDetail.emptySubtitle' => 'Finish a quiz in this deck to see your score range, topic breakdown, and past attempts.',
			'learn.main.stats.deckDetail.backAction' => 'Back',
			'learn.main.stats.deckDetail.metaSummary' => ({required num n, required Object pace, required Object totalTime}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 quiz • ${pace} per question • ${totalTime} total', other: '${n} quizzes • ${pace} per question • ${totalTime} total', ), 
			'learn.main.stats.deckDetail.overview.highest' => 'Highest',
			'learn.main.stats.deckDetail.overview.lowest' => 'Lowest',
			'learn.main.stats.deckDetail.overview.upFromFirst' => ({required Object delta}) => 'Up ${delta}% from 1st quiz',
			'learn.main.stats.deckDetail.overview.downFromFirst' => ({required Object delta}) => 'Down ${delta}% from 1st quiz',
			'learn.main.stats.deckDetail.overview.sameAsFirst' => 'Same as 1st quiz',
			'learn.main.stats.deckDetail.overview.firstQuiz' => '1st quiz',
			'learn.main.stats.deckDetail.breakdowns.byCategoryTitle' => 'By topic',
			'learn.main.stats.deckDetail.breakdowns.byDifficultyTitle' => 'By difficulty',
			'learn.main.stats.deckDetail.breakdowns.uncategorized' => 'Uncategorized',
			'learn.main.stats.deckDetail.history.sectionTitle' => 'Past quizzes',
			'learn.main.stats.deckDetail.history.scoreLine' => ({required Object correct, required Object total}) => '${correct} of ${total} right',
			'learn.main.stats.deckDetail.history.skippedCount' => ({required Object count}) => '${count} skipped',
			'learn.main.stats.deckDetail.history.bestBadge' => 'Best',
			'learn.main.stats.deckDetail.history.deltaAbove' => ({required Object delta}) => '+${delta}% vs avg',
			'learn.main.stats.deckDetail.history.deltaBelow' => ({required Object delta}) => '${delta}% vs avg',
			'learn.main.stats.deckDetail.history.today' => 'Today',
			'learn.main.stats.deckDetail.history.yesterday' => 'Yesterday',
			'learn.main.stats.deckDetail.history.attemptNumber' => ({required Object n}) => 'Attempt #${n}',
			'learn.main.stats.deckDetail.history.deltaSame' => 'On avg',
			'learn.main.stats.deckDetail.history.paceFaster' => ({required Object delta}) => 'Faster -${delta}s/q',
			'learn.main.stats.deckDetail.history.paceSlower' => ({required Object delta}) => 'Slower +${delta}s/q',
			'learn.main.stats.deckDetail.history.newBestBadge' => 'New best',
			'learn.main.stats.deckDetail.history.months.0' => 'Jan',
			'learn.main.stats.deckDetail.history.months.1' => 'Feb',
			'learn.main.stats.deckDetail.history.months.2' => 'Mar',
			'learn.main.stats.deckDetail.history.months.3' => 'Apr',
			'learn.main.stats.deckDetail.history.months.4' => 'May',
			'learn.main.stats.deckDetail.history.months.5' => 'Jun',
			'learn.main.stats.deckDetail.history.months.6' => 'Jul',
			'learn.main.stats.deckDetail.history.months.7' => 'Aug',
			'learn.main.stats.deckDetail.history.months.8' => 'Sep',
			'learn.main.stats.deckDetail.history.months.9' => 'Oct',
			'learn.main.stats.deckDetail.history.months.10' => 'Nov',
			'learn.main.stats.deckDetail.history.months.11' => 'Dec',
			'learn.main.stats.attemptDetail.title' => 'Quiz Summary',
			'learn.main.stats.attemptDetail.notFoundTitle' => 'Quiz attempt not found',
			'learn.main.stats.attemptDetail.notFoundSubtitle' => 'This quiz record may have been deleted.',
			'learn.main.stats.attemptDetail.backAction' => 'Back',
			'learn.main.stats.attemptDetail.overview.score' => 'Score',
			'learn.main.stats.attemptDetail.overview.scoreSubtitle' => ({required Object correct, required Object total}) => '${correct} of ${total} right',
			'learn.main.stats.attemptDetail.overview.timeTaken' => 'Time taken',
			'learn.main.stats.attemptDetail.overview.paceSubtitle' => ({required Object pace}) => '${pace} per question',
			'learn.main.stats.attemptDetail.overview.bestStreak' => 'Best streak',
			'learn.main.stats.attemptDetail.overview.streakSubtitle' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 in a row', other: '${n} in a row', ), 
			'learn.main.stats.attemptDetail.overview.vsDeckAvg' => 'Vs deck avg',
			'learn.main.stats.attemptDetail.overview.aboveDeckAvg' => ({required Object delta}) => '+${delta}% above',
			'learn.main.stats.attemptDetail.overview.belowDeckAvg' => ({required Object delta}) => '${delta}% below',
			'learn.main.stats.attemptDetail.overview.sameAsDeckAvg' => 'Right on avg',
			'learn.main.stats.attemptDetail.overview.deckAvgSubtitle' => ({required Object avg}) => 'Deck avg: ${avg}%',
			'learn.main.stats.attemptDetail.overview.onlyAttemptValue' => '1st quiz',
			'learn.main.stats.attemptDetail.overview.onlyAttemptSubtitle' => 'No prior quizzes',
			'learn.main.stats.attemptDetail.overview.deletedDeckValue' => '—',
			'learn.main.stats.attemptDetail.overview.deletedDeckSubtitle' => 'Deck deleted',
			'learn.main.stats.attemptDetail.breakdownTitle' => 'Answer breakdown',
			'learn.main.stats.attemptDetail.byCategoryTitle' => 'By topic',
			'learn.main.stats.attemptDetail.byDifficultyTitle' => 'By difficulty',
			'learn.main.stats.attemptDetail.uncategorized' => 'Uncategorized',
			'learn.main.stats.attemptDetail.questions.sectionTitle' => ({required Object count}) => 'Questions (${count})',
			'learn.main.stats.attemptDetail.questions.questionNumber' => ({required Object n}) => 'Q${n}',
			'learn.main.stats.attemptDetail.questions.deletedQuestion' => 'This question was deleted from your question bank.',
			'learn.main.stats.attemptDetail.questions.outcomeCorrect' => 'Right',
			'learn.main.stats.attemptDetail.questions.outcomeIncorrect' => 'Wrong',
			'learn.main.stats.attemptDetail.questions.outcomeSkipped' => 'Skipped',
			'learn.main.stats.attemptDetail.questions.yourChoiceBadge' => 'Your choice',
			'learn.main.stats.attemptDetail.questions.correctAnswerBadge' => 'Correct answer',
			'learn.main.stats.attemptDetail.questions.explanationLabel' => 'Explanation',
			'learn.main.focusArea.weakestCategory' => ({required Object category, required Object accuracy}) => '${category} • ${accuracy}%',
			'learn.main.focusArea.missedSummary' => ({required Object count}) => '${count} wrong or skipped questions from your latest attempt',
			'learn.main.focusArea.topMissedLabel' => 'Needs review',
			'learn.main.focusArea.retryMissed' => ({required Object count}) => 'Review wrong & skipped (${count})',
			'learn.main.focusArea.drillTitle' => 'Review latest attempt',
			'learn.main.focusArea.questionProgress' => ({required Object current, required Object total}) => 'Question ${current} of ${total}',
			'learn.main.focusArea.checkAnswer' => 'Check answer',
			'learn.main.focusArea.nextQuestion' => 'Next question',
			'learn.main.focusArea.finishDrill' => 'Finish review',
			'learn.main.focusArea.drillCompleteTitle' => 'Review complete!',
			'learn.main.focusArea.drillCompleteSummary' => ({required Object correct, required Object total}) => 'You answered ${correct} of ${total} wrong or skipped questions correctly. This review is not saved.',
			'learn.main.focusArea.tryAgain' => 'Practice again',
			'learn.main.focusArea.title' => 'Focus area',
			'learn.main.focusArea.uncategorized' => 'Uncategorized',
			'learn.main.focusArea.weakestCategorySummary' => ({required Object category, required Object accuracy}) => 'Lowest accuracy: ${category} (${accuracy}%). Practice wrong & skipped questions from your latest attempt (not saved).',
			'learn.main.focusArea.missedCountSummary' => ({required Object count}) => '${count} wrong or skipped questions from your latest attempt. Practice them again—results aren\'t saved.',
			'learn.main.focusArea.retryMissedAction' => ({required Object count}) => 'Review Wrong & Skipped (${count})',
			'learn.main.focusArea.reviewDisclaimer' => 'Practice only — replays wrong and skipped questions from your latest attempt without saving results.',
			'learn.main.focusArea.practiceProgress' => ({required Object current, required Object total}) => 'Question ${current} of ${total}',
			'learn.main.focusArea.practiceScore' => ({required Object correct, required Object total}) => '${correct}/${total}',
			'learn.main.focusArea.nextQuestionAction' => 'Next question',
			'learn.main.focusArea.dismissAction' => 'Remove focus area',
			'learn.main.progress.todayGoal' => 'Today\'s Goal',
			'learn.main.progress.goalCompleted' => 'Daily Goal Reached!',
			'learn.main.progress.answeredSummary' => ({required Object answered, required Object goal}) => '${answered} of ${goal} questions answered this day',
			'learn.main.progress.weekdays.0' => 'Mon',
			'learn.main.progress.weekdays.1' => 'Tue',
			'learn.main.progress.weekdays.2' => 'Wed',
			'learn.main.progress.weekdays.3' => 'Thu',
			'learn.main.progress.weekdays.4' => 'Fri',
			'learn.main.progress.weekdays.5' => 'Sat',
			'learn.main.progress.weekdays.6' => 'Sun',
			'learn.main.progress.dayBreakdownTitle' => 'Study breakdown',
			'learn.main.progress.totalTimeLabel' => 'Study time',
			'learn.main.progress.quizAccuracyLabel' => 'Quiz accuracy',
			'learn.main.progress.inProgressStatus' => 'In progress',
			'learn.main.progress.openCalendar' => 'Open full calendar',
			'learn.main.progress.goalCompleteStreakLit' => 'Today\'s goal complete — streak lit!',
			'learn.main.progress.remainingToIgniteStreak' => ({required Object count}) => '${count} more to ignite today\'s streak',
			'learn.main.progress.remainingToStartStreak' => ({required Object count}) => '${count} more to start a streak',
			'learn.main.progress.bestStreak' => ({required Object days}) => 'Best: ${days}d',
			'learn.main.progress.calendarTitle' => 'Activity calendar',
			'learn.main.progress.previousMonth' => 'Previous month',
			'learn.main.progress.nextMonth' => 'Next month',
			'learn.main.progress.goalDaysLabel' => 'Goal days',
			'learn.main.progress.practicedLabel' => 'Practiced',
			'learn.main.progress.bestRunLabel' => 'Best run',
			'learn.main.progress.noActivityOnDay' => 'No completed study sessions on this day.',
			'learn.main.progress.flashcardSessionCount' => ({required Object count}) => '${count} cards reviewed',
			'learn.main.progress.quizSessionScore' => ({required Object correct, required Object total}) => '${correct}/${total} correct',
			'learn.main.actions.viewAllQuestions' => 'View all questions',
			'learn.main.actions.help' => 'Help',
			'learn.main.helpDialog.title' => 'Help',
			'learn.main.helpDialog.message' => 'This help guide is currently being worked on and will be available in a future update.',
			'learn.main.decks.dueCount' => ({required Object count}) => '${count} due',
			'learn.main.decks.sectionTitle' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 Deck', other: '${n} Decks', ), 
			'learn.main.decks.questionCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 question', other: '${n} questions', ), 
			'learn.main.decks.actions.edit' => 'Edit deck',
			'learn.main.decks.actions.generateMore' => 'Add more questions',
			'learn.main.decks.deleteDialog.title' => 'Delete deck?',
			'learn.main.decks.deleteDialog.message' => ({required Object name}) => 'Delete "${name}"? Your study streak and past attempts will be kept.',
			'learn.main.empty.title' => 'No decks yet',
			'learn.main.empty.subtitle' => 'Generate a quiz from your scanned documents or import a JSON deck to start practicing.',
			'learn.main.empty.cta' => 'Create Deck',
			'learn.deckDetail.cover.chooseIcon' => 'Choose icon',
			'learn.deckDetail.cover.chooseImage' => 'Choose image',
			'learn.deckDetail.cover.removeImage' => 'Reset to default',
			'learn.deckDetail.cover.iconPickerTitle' => 'Choose Icon',
			'learn.deckDetail.cover.searchIconsHint' => 'Search icons...',
			'learn.deckDetail.cover.noIconsFound' => 'No matching icons',
			'learn.deckDetail.cover.categories.all' => 'All',
			'learn.deckDetail.cover.categories.study' => 'Study',
			'learn.deckDetail.cover.categories.science' => 'Science',
			'learn.deckDetail.cover.categories.math' => 'Math',
			'learn.deckDetail.cover.categories.biology' => 'Bio & Health',
			'learn.deckDetail.cover.categories.tech' => 'Tech',
			'learn.deckDetail.cover.categories.humanities' => 'Languages & Law',
			'learn.deckDetail.cover.categories.business' => 'Business',
			'learn.deckDetail.cover.categories.arts' => 'Arts & Life',
			'learn.deckDetail.modes.quiz.title' => 'Start Quiz',
			'learn.deckDetail.modes.quiz.subtitle' => 'Test your recall and keep your streak alive',
			'learn.deckDetail.modes.flashcards.title' => 'Flashcards',
			'learn.deckDetail.modes.flashcards.subtitle' => 'Flip, self-rate, and master tricky cards',
			'learn.deckEdit.title' => 'Edit Deck',
			'learn.deckEdit.leaveDialog.title' => 'Discard changes?',
			'learn.deckEdit.leaveDialog.message' => 'Your unsaved edits will be lost if you leave now.',
			'learn.deckEdit.leaveDialog.confirm' => 'Discard',
			'learn.deckEdit.renameSection.title' => 'Deck Details',
			'learn.deckEdit.renameSection.nameLabel' => 'Deck name',
			'learn.deckEdit.renameSection.nameHint' => 'Enter deck name',
			'learn.deckEdit.renameSection.nameRequired' => 'Deck name cannot be empty.',
			'learn.deckEdit.removeQuestionDialog.title' => 'Remove question from deck?',
			'learn.deckEdit.removeQuestionDialog.message' => ({required Object name}) => 'Remove this question from "${name}"? It will remain in your question bank and any other decks.',
			'learn.deckEdit.removeQuestionDialog.confirm' => 'Remove',
			'learn.deckEdit.questionsSection.title' => ({required Object count}) => 'Questions (${count})',
			'learn.deckEdit.questionsSection.addQuestion' => 'Add question',
			'learn.deckEdit.questionsSection.allQuestionsAdded' => 'All questions from your question bank are already in this deck.',
			'learn.deckEdit.questionsSection.uncategorized' => 'Uncategorized',
			'learn.deckEdit.questionsSection.empty' => ({required Object min}) => 'No questions in this deck yet. Add at least ${min} question to save.',
			'learn.deckEdit.questionDialog.choicesLabel' => 'Choices',
			'learn.deckEdit.questionDialog.answerLabel' => 'Answer',
			'learn.deckEdit.questionDialog.blanksLabel' => 'Blanks',
			'learn.deckEdit.questionDialog.ownedByLabel' => 'In decks',
			'learn.deckEdit.questionDialog.notInAnySavedDeck' => 'Not saved in any deck yet',
			'learn.deckEdit.questionDialog.removeFromDeckTooltip' => 'Remove from deck',
			'learn.deckEdit.questionDialog.editQuestionTooltip' => 'Edit question',
			'learn.deckEdit.addFlow.selectCategoryTitle' => 'Choose Category',
			'learn.deckEdit.addFlow.selectCategorySubtitle' => 'Select a category to browse available questions.',
			'learn.deckEdit.addFlow.selectDifficultyTitle' => 'Choose Difficulty',
			'learn.deckEdit.addFlow.selectDifficultySubtitle' => ({required Object category}) => 'Select a difficulty level for ${category}.',
			'learn.deckEdit.addFlow.selectQuestionTitle' => 'Select Question',
			'learn.deckEdit.addFlow.noMatchingQuestions' => 'No unadded questions found for this category and difficulty.',
			'learn.deckEdit.addFlow.confirm' => 'Confirm',
			'learn.deckEdit.saveDialog.title' => 'Save changes?',
			'learn.deckEdit.saveDialog.message' => ({required Object name}) => 'Save your changes to "${name}"?',
			'learn.deckEdit.validation.minimumRequired' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'A deck must have at least 1 question before saving or leaving.', other: 'A deck must have at least ${n} questions before saving or leaving.', ), 
			'learn.generate.title' => 'Create Deck',
			'learn.generate.queued' => 'Deck generation has been queued',
			'learn.generate.deckName' => 'Deck name (optional)',
			'learn.generate.deckNameHint' => 'e.g., Biology Chapter 4, Chemical Preparations...',
			'learn.generate.source.pages' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 page selected', other: '${n} pages selected', ), 
			'learn.generate.source.untranscribed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 page has no transcription yet (will read from image)', other: '${n} pages have no transcription yet (will read from images)', ), 
			'learn.generate.questionCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 question', other: '${n} questions', ), 
			'learn.generate.questionCountHint' => 'Change this in Settings.',
			'learn.generate.kinds.label' => 'Question types',
			'learn.generate.kinds.multipleChoice' => 'Multiple choice',
			'learn.generate.kinds.trueFalse' => 'True / False',
			'learn.generate.kinds.identification' => 'Identification',
			'learn.generate.kinds.fillInTheBlank' => 'Fill in the blank',
			'learn.generate.difficulty.label' => 'Difficulty',
			'learn.generate.difficulty.any' => 'Any difficulty',
			'learn.generate.difficulty.easy' => 'Easy',
			'learn.generate.difficulty.medium' => 'Medium',
			'learn.generate.difficulty.hard' => 'Hard',
			'learn.generate.instructions.label' => 'Custom instructions (optional)',
			'learn.generate.instructions.hint' => 'e.g., Focus on definitions, formulas, or key concepts...',
			'learn.generate.actions.generate' => 'Create Deck',
			'learn.generate.errors.queue' => 'Could not queue deck generation. Please try again.',
			'learn.create.name.title' => 'Name Your Deck',
			'learn.create.name.subtitle' => 'Pick a name now; you can change it later.',
			'learn.create.name.label' => 'Deck name',
			'learn.create.name.hint' => 'e.g., Biology midterm',
			'learn.create.name.shuffle' => 'Suggest another name',
			'learn.create.name.errors.empty' => 'Give your deck a name to continue',
			'learn.create.quickScan.title' => 'Scan pages',
			'learn.create.quickScan.savedToDocuments' => ({required String name}) => 'Saved scans to "${name}".',
			'learn.create.quickScan.savedWithIssues' => ({required String name, required String error}) => 'Saved scans to "${name}", with issues: ${error}',
			'learn.create.quickScan.saveFailed' => 'Quiz generated, but saving your scans failed.',
			'learn.create.quickScan.saveFailedWithReason' => ({required String error}) => 'Quiz generated, but saving your scans failed: ${error}',
			'learn.create.quickScan.sectionTitle' => ({required int count, required int max}) => 'Scanned (${count}/${max})',
			'learn.create.quickScan.emptyTitle' => 'No pages scanned yet',
			'learn.create.quickScan.emptySubtitle' => ({required int max}) => 'Scan up to ${max} pages to generate quiz questions.',
			'learn.create.quickScan.scanPages' => 'Scan pages',
			'learn.create.quickScan.scanAgain' => 'Scan again',
			'learn.create.quickScan.limitReached' => ({required int max}) => 'Limit reached (${max}/${max})',
			'learn.create.quickScan.saveDocumentsLabel' => 'Save documents as well',
			'learn.create.quickScan.excessPruned' => ({required int max, required int dropped}) => 'Max ${max} pages — ${dropped} extra skipped.',
			'learn.create.quickScan.scanFailed' => 'Could not open the scanner. Please try again.',
			'learn.create.methods.scanGenerate.title' => 'Scan & generate',
			'learn.create.methods.scanGenerate.subtitle' => 'Scan pages right now and turn them into questions',
			'learn.create.methods.title' => 'Choose Question Source',
			'learn.create.methods.appendTitle' => 'Choose Source to Add',
			'learn.create.methods.generateDocuments.title' => 'From your documents',
			'learn.create.methods.generateDocuments.subtitle' => 'Generate questions from scanned pages',
			'learn.create.methods.generateNotes.title' => 'From your notes',
			'learn.create.methods.generateNotes.subtitle' => 'Paste or type notes to generate from',
			'learn.create.methods.importJson.title' => 'Import JSON',
			'learn.create.methods.importJson.subtitle' => 'Bring in a deck or questions from a file',
			'learn.create.methods.selectExisting.title' => 'Pick existing questions',
			'learn.create.methods.selectExisting.subtitle' => 'Build a deck from your question bank',
			'learn.create.documents.title' => 'Generate From Documents',
			'learn.create.documents.appendTitle' => 'Add From Documents',
			'learn.create.documents.subtitle' => 'Select whole document groups or specific pages to generate questions from. Documents that have been generated from before already are not included here.',
			'learn.create.notes.title' => 'Generate From Notes',
			'learn.create.notes.appendTitle' => 'Add From Notes',
			'learn.create.notes.subtitle' => 'Paste or type your study notes to generate questions from.',
			'learn.create.generateOptions.title' => 'Generation Options',
			'learn.create.generateOptions.subtitle' => 'Customize question types, difficulty, and extra instructions before queuing.',
			'learn.create.importJson.title' => 'Import From JSON',
			'learn.create.importJson.subtitle' => 'Choose a .json file or paste exported quiz JSON to preview and import.',
			'learn.create.selectExisting.title' => 'Pick Existing Questions',
			'learn.create.selectExisting.appendTitle' => 'Add Existing Questions',
			'learn.create.selectExisting.subtitle' => 'Select questions from your question bank to include in this deck.',
			'learn.create.selectExisting.appendSubtitle' => 'Select questions from your question bank to add to this deck.',
			'learn.create.rules.title' => 'Question rules',
			'learn.create.rules.prompt' => 'Every question needs a prompt.',
			'learn.create.rules.correctOption' => ({required Object n}) => 'Exactly ${n} option must be marked correct.',
			'learn.create.rules.trueFalse' => ({required Object n}) => 'True/false questions have exactly ${n} options.',
			'learn.create.rules.multipleChoice' => ({required Object n}) => 'Multiple-choice questions need at least ${n} options.',
			'learn.create.rules.optionLabels' => 'Option labels cannot be empty.',
			'learn.sourcePicker.title' => 'Create Deck',
			'learn.sourcePicker.subtitle' => 'Choose a source to generate a new quiz or import questions.',
			'learn.sourcePicker.appendTitle' => 'Add Questions',
			'learn.sourcePicker.appendDisclaimer' => 'A used document is not included in the options for generation. Select existing questions instead.',
			'learn.sourcePicker.modes.generate' => 'Generate',
			'learn.sourcePicker.modes.importJson' => 'Import',
			'learn.sourcePicker.modes.selectExisting' => 'Select',
			'learn.sourcePicker.tabs.documents' => 'Documents',
			'learn.sourcePicker.tabs.notes' => 'Notes',
			'learn.sourcePicker.groupMeta' => ({required Object pages, required Object transcribed}) => '${pages} pages · ${transcribed} transcribed',
			'learn.sourcePicker.actions.pickPages' => 'Select specific pages',
			'learn.sourcePicker.actions.continueWithPages' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Continue with 1 page', other: 'Continue with ${n} pages', ), 
			'learn.sourcePicker.actions.continueNext' => 'Continue',
			'learn.sourcePicker.actions.importDeck' => 'Import',
			'learn.sourcePicker.actions.createDeck' => 'Create Deck',
			'learn.sourcePicker.actions.createDeckWithCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Create Deck (1 question)', other: 'Create Deck (${n} questions)', ), 
			'learn.sourcePicker.actions.addQuestions' => 'Add Questions',
			'learn.sourcePicker.actions.addQuestionsWithCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Add 1 question', other: 'Add ${n} questions', ), 
			'learn.sourcePicker.existingSection.deckNameLabel' => 'Deck name (optional)',
			'learn.sourcePicker.existingSection.deckNameHint' => 'e.g., Midterm Review, Key Terms...',
			'learn.sourcePicker.existingSection.defaultDeckName' => 'Custom Deck',
			'learn.sourcePicker.existingSection.searchHint' => 'Search questions...',
			'learn.sourcePicker.existingSection.allCategories' => 'All topics',
			'learn.sourcePicker.existingSection.selectedCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 selected', other: '${n} selected', ), 
			'learn.sourcePicker.existingSection.selectAll' => 'Select all',
			'learn.sourcePicker.existingSection.clear' => 'Clear',
			'learn.sourcePicker.existingSection.emptyBank' => 'No questions in your question bank yet.',
			'learn.sourcePicker.existingSection.noMatches' => 'No questions match your search or filters.',
			'learn.sourcePicker.existingSection.loadFailed' => 'Could not load your questions.',
			'learn.sourcePicker.existingSection.createdDeck' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Created deck with 1 question', other: 'Created deck with ${n} questions', ), 
			'learn.sourcePicker.existingSection.addedQuestions' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Added 1 question to deck', other: 'Added ${n} questions to deck', ), 
			'learn.sourcePicker.notesInput.label' => 'Study notes',
			'learn.sourcePicker.notesInput.hint' => 'Paste or type notes to generate questions from...',
			'learn.sourcePicker.importSection.chooseFile' => 'Choose .json file',
			'learn.sourcePicker.importSection.removeFile' => 'Remove file',
			'learn.sourcePicker.importSection.orDivider' => 'OR',
			'learn.sourcePicker.importSection.invalidFileEncoding' => 'Could not read file as UTF-8 JSON.',
			'learn.sourcePicker.importSection.label' => 'Quiz JSON',
			'learn.sourcePicker.importSection.hint' => 'Paste exported deck JSON or a list of questions...',
			'learn.sourcePicker.importSection.pasteFromClipboard' => 'Paste',
			'learn.sourcePicker.importSection.clear' => 'Clear',
			'learn.sourcePicker.importSection.clipboardEmpty' => 'Clipboard is empty.',
			'learn.sourcePicker.importSection.deckNameLabel' => 'Deck name (optional)',
			'learn.sourcePicker.importSection.defaultDeckName' => 'Imported Deck',
			'learn.sourcePicker.importSection.invalidJson' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 validation error', other: '${n} validation errors', ), 
			'learn.sourcePicker.importSection.previewDecks' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 deck', other: '${n} decks', ), 
			'learn.sourcePicker.importSection.previewQuestions' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 question', other: '${n} questions', ), 
			'learn.sourcePicker.importSection.importedDecks' => ({required num n, required Object questions}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Imported 1 deck (${questions} questions)', other: 'Imported ${n} decks (${questions} questions)', ), 
			'learn.sourcePicker.importSection.importedQuestions' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Imported 1 question', other: 'Imported ${n} questions', ), 
			'learn.sourcePicker.empty.title' => 'No scanned documents yet',
			'learn.sourcePicker.empty.subtitle' => 'Scan documents first, or switch to Notes to paste study material.',
			'learn.sourcePicker.errors.loadFailed' => 'Could not load your scanned documents.',
			'learn.questionBank.title' => 'All Questions',
			'learn.questionBank.addQuestionTooltip' => 'Add question',
			'learn.questionBank.empty' => 'No questions in your question bank yet.',
			_ => null,
		} ?? switch (path) {
			'learn.questionBank.uncategorized' => 'Uncategorized',
			'learn.questionBank.dialog.removeFromDecks' => 'Remove from deck...',
			'learn.questionBank.dialog.deleteQuestionTooltip' => 'Delete question',
			'learn.questionBank.dialog.editQuestionTooltip' => 'Edit question',
			'learn.questionBank.minQuestionsDialog.title' => 'Cannot delete yet',
			'learn.questionBank.minQuestionsDialog.message' => ({required int min}) => 'Decks must keep at least ${min} questions. Deselect questions belonging to these decks first:',
			'learn.questionBank.minQuestionsDialog.deckBreakdown' => ({required int current, required int removing, required int remaining, required int min}) => '${current} now · removing ${removing} · ${remaining} left (min ${min})',
			'learn.questionBank.deleteDialog.title' => 'Delete question?',
			'learn.questionBank.deleteDialog.message' => 'This question will be permanently deleted and removed from all decks it belongs to. Your study stats and past attempt history will remain safe.',
			'learn.questionBank.deleteDialog.confirm' => 'Delete',
			'learn.questionBank.removeFromDecksSheet.title' => 'Remove from deck',
			'learn.questionBank.removeFromDecksSheet.subtitle' => 'Select the decks to remove this question from. Decks at the minimum question limit cannot be selected.',
			'learn.questionBank.removeFromDecksSheet.confirm' => 'Confirm',
			'learn.questionBank.sectionTitle' => 'All questions',
			'learn.questionBank.deleteSelectedDialog.title' => ({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Delete ${n} question?', other: 'Delete ${n} questions?', ), 
			'learn.questionBank.deleteSelectedDialog.message' => ({required int n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'This question will be removed from the bank and any decks using it. Past quiz stats stay intact, and this cannot be undone.', other: 'These ${n} questions will be removed from the bank and any decks using them. Past quiz stats stay intact, and this cannot be undone.', ), 
			'learn.questionEdit.title' => 'Edit Question',
			'learn.questionEdit.createTitle' => 'Add Question',
			'learn.questionEdit.promptLabel' => 'Question',
			'learn.questionEdit.promptHint' => 'Enter the question prompt...',
			'learn.questionEdit.promptRequired' => 'Question prompt cannot be empty.',
			'learn.questionEdit.categoryLabel' => 'Category',
			'learn.questionEdit.existingCategoryMode' => 'Choose existing',
			'learn.questionEdit.newCategoryMode' => 'Add new',
			'learn.questionEdit.selectCategoryHint' => 'Select a category',
			'learn.questionEdit.newCategoryHint' => 'Enter new category name...',
			'learn.questionEdit.uncategorized' => 'Uncategorized',
			'learn.questionEdit.difficultyLabel' => 'Difficulty',
			'learn.questionEdit.kindLabel' => 'Question type',
			'learn.questionEdit.optionsLabel' => 'Choices & correct answer',
			'learn.questionEdit.trueFalseHint' => 'Select the correct answer.',
			'learn.questionEdit.multipleChoiceHint' => 'Select one or more correct answers.',
			'learn.questionEdit.identificationAnswerLabel' => 'Correct answer',
			'learn.questionEdit.identificationHint' => 'Enter the answer to be typed.',
			'learn.questionEdit.identificationAnswerHint' => 'Expected answer',
			'learn.questionEdit.blanksLabel' => 'Blanks & answers',
			'learn.questionEdit.fillInTheBlankHint' => 'Add each blank in order and enter its expected answer.',
			'learn.questionEdit.blankLabelHint' => ({required Object n}) => 'Blank ${n} label (optional)',
			'learn.questionEdit.blankAnswerHint' => ({required Object n}) => 'Answer for blank ${n}',
			'learn.questionEdit.optionHint' => ({required Object n}) => 'Choice ${n}',
			'learn.questionEdit.addOption' => 'Add choice',
			'learn.questionEdit.addBlank' => 'Add blank',
			'learn.questionEdit.removeOptionTooltip' => 'Remove choice',
			'learn.questionEdit.validation.emptyOption' => 'All choices must have text.',
			'learn.questionEdit.validation.missingCorrect' => 'Select at least one correct answer.',
			'learn.questionEdit.validation.minimumOptions' => 'Provide at least 2 choices.',
			'learn.questionEdit.saveDialog.title' => 'Save question?',
			'learn.questionEdit.saveDialog.message' => 'Update this question across all decks that use it?',
			'learn.questionEdit.createSaveDialog.title' => 'Add question?',
			'learn.questionEdit.createSaveDialog.message' => 'Add this question to your question bank?',
			'learn.attemptResumeDialog.flashcardsTitle' => 'Continue flashcards?',
			'learn.attemptResumeDialog.quizTitle' => 'Continue quiz?',
			'learn.attemptResumeDialog.message' => ({required Object answered, required Object total}) => 'You have an unfinished session (${answered} of ${total} completed). Would you like to continue where you left off or restart?',
			'learn.attemptResumeDialog.continueAction' => 'Continue',
			'learn.attemptResumeDialog.restartAction' => 'Restart',
			'learn.flashcards.defaultTitle' => 'Flashcards',
			'learn.flashcards.cardsLeft' => ({required Object count}) => 'Cards left: ${count}',
			'learn.flashcards.tapToFlip' => 'Tap card to reveal answer',
			'learn.flashcards.rateSectionTitle' => 'How well did you remember this?',
			'learn.flashcards.ratings.again' => 'Try again please!',
			'learn.flashcards.ratings.hard' => 'Not that good...',
			'learn.flashcards.ratings.good' => 'Good enough',
			'learn.flashcards.ratings.easy' => 'Very well!',
			'learn.flashcards.ratings.now' => 'Now',
			'learn.flashcards.ratingTooltips.again' => 'Forgot it — practice this card again shortly',
			'learn.flashcards.ratingTooltips.hard' => 'Hard to recall — review again sooner',
			'learn.flashcards.ratingTooltips.good' => 'Recalled after thinking — review at the normal interval',
			'learn.flashcards.ratingTooltips.easy' => 'Instant recall — push the next review further out',
			'learn.flashcards.caughtUp.message' => ({required Object nextDue}) => 'You\'re all caught up! Next card is due in ${nextDue}.',
			'learn.flashcards.caughtUp.studyAhead' => 'Study ahead',
			'learn.flashcards.complete.message' => 'No more questions for this deck. Would you like to try the quiz now?',
			'learn.flashcards.complete.tryQuiz' => 'Try Quiz',
			'learn.flashcards.complete.tryAgain' => 'Try again',
			'learn.quizSession.title' => 'Quiz',
			'learn.quizSession.emptyDeck' => 'This deck has no questions yet.',
			'learn.quizSession.backToDeck' => 'Back to deck',
			'learn.quizSession.questionCounter' => ({required Object current, required Object total}) => '${current} / ${total}',
			'learn.quizSession.accuracyChip' => ({required Object correct, required Object answered}) => '${correct}/${answered}',
			'learn.quizSession.skipAction' => 'Skip',
			'learn.quizSession.nextAction' => 'Next',
			'learn.quizSession.submitAction' => 'Submit',
			'learn.quizSession.identificationHint' => 'Type your answer',
			'learn.quizSession.blankFallback' => ({required Object number}) => 'Blank ${number}',
			'learn.quizSession.yourAnswerBadge' => 'Your answer',
			'learn.quizSession.yourChoiceBadge' => 'Your choice',
			'learn.quizSession.correctAnswerLabel' => 'Correct answer',
			'learn.quizSession.noAnswer' => 'No answer',
			'learn.quizSession.resumePrompt.title' => 'Continue your quiz?',
			'learn.quizSession.resumePrompt.description' => ({required Object answered, required Object total}) => 'You already answered ${answered} of ${total} questions in an unfinished session.',
			'learn.quizSession.resumePrompt.continueAction' => 'Continue quiz',
			'learn.quizSession.resumePrompt.resetAction' => 'Start over',
			'learn.quizSession.retryPrompt.title' => 'Redemption round?',
			'learn.quizSession.retryPrompt.description' => ({required Object count}) => 'You missed or skipped ${count} questions. Would you like to shuffle and re-answer them now?',
			'learn.quizSession.retryPrompt.yesAction' => ({required Object count}) => 'Re-answer (${count})',
			'learn.quizSession.retryPrompt.noAction' => 'See results',
			'learn.quizSession.results.summaryTitle' => 'Summary',
			'learn.quizSession.results.performanceStatsTitle' => 'Performance Stats',
			'learn.quizSession.results.tryAgain' => 'Try again',
			'learn.quizSession.results.seeStats' => 'See stats',
			'learn.quizSession.results.accuracyTitle' => 'Accuracy',
			'learn.quizSession.results.correctLabel' => 'Correct',
			'learn.quizSession.results.incorrectLabel' => 'Incorrect',
			'learn.quizSession.results.skippedLabel' => 'Skipped',
			'learn.quizSession.results.bestStreakLabel' => 'Best streak',
			'learn.quizSession.results.timeTakenLabel' => 'Time taken',
			'learn.quizSession.results.byCategoryTitle' => 'By category',
			'learn.quizSession.results.byDifficultyTitle' => 'By difficulty',
			'learn.quizSession.results.uncategorized' => 'Uncategorized',
			'learn.quizSession.results.difficulty.easy' => 'Easy',
			'learn.quizSession.results.difficulty.medium' => 'Medium',
			'learn.quizSession.results.difficulty.hard' => 'Hard',
			'learn.quizSession.results.titles.amazing.0' => 'Amazing!',
			'learn.quizSession.results.titles.amazing.1' => 'Unstoppable!',
			'learn.quizSession.results.titles.amazing.2' => 'Masterclass performance!',
			'learn.quizSession.results.titles.amazing.3' => 'Phenomenal work!',
			'learn.quizSession.results.titles.amazing.4' => 'You crushed it!',
			'learn.quizSession.results.titles.amazing.5' => 'Near perfection!',
			'learn.quizSession.results.titles.amazing.6' => 'Brilliant effort!',
			'learn.quizSession.results.titles.amazing.7' => 'Top of the class!',
			'learn.quizSession.results.titles.amazing.8' => 'Outstanding focus!',
			'learn.quizSession.results.titles.amazing.9' => 'Flawless momentum!',
			'learn.quizSession.results.titles.wellDone.0' => 'Well done!',
			'learn.quizSession.results.titles.wellDone.1' => 'Great job!',
			'learn.quizSession.results.titles.wellDone.2' => 'Strong finish!',
			'learn.quizSession.results.titles.wellDone.3' => 'Impressive accuracy!',
			'learn.quizSession.results.titles.wellDone.4' => 'Solid mastery!',
			'learn.quizSession.results.titles.wellDone.5' => 'You really know your stuff!',
			'learn.quizSession.results.titles.wellDone.6' => 'Sharp thinking!',
			'learn.quizSession.results.titles.wellDone.7' => 'Way to go!',
			'learn.quizSession.results.titles.wellDone.8' => 'Keep that momentum alive!',
			'learn.quizSession.results.titles.wellDone.9' => 'Very nicely played!',
			'learn.quizSession.results.titles.reviewMore.0' => 'Review for some more.',
			'learn.quizSession.results.titles.reviewMore.1' => 'Good progress, keep going!',
			'learn.quizSession.results.titles.reviewMore.2' => 'You\'re getting the hang of it!',
			'learn.quizSession.results.titles.reviewMore.3' => 'Solid foundation—polish the rest!',
			'learn.quizSession.results.titles.reviewMore.4' => 'More than halfway there!',
			'learn.quizSession.results.titles.reviewMore.5' => 'Nice effort—a quick review will lock it in!',
			'learn.quizSession.results.titles.reviewMore.6' => 'Steady progress!',
			'learn.quizSession.results.titles.reviewMore.7' => 'Almost in the groove!',
			'learn.quizSession.results.titles.reviewMore.8' => 'Good run—revisit the tricky ones!',
			'learn.quizSession.results.titles.reviewMore.9' => 'Promising start, keep practicing!',
			'learn.quizSession.results.titles.getToWork.0' => 'Let\'s get to work!',
			'learn.quizSession.results.titles.getToWork.1' => 'Time to sharpen those concepts!',
			'learn.quizSession.results.titles.getToWork.2' => 'Warm-up complete—let\'s build on it!',
			'learn.quizSession.results.titles.getToWork.3' => 'Good practice run, now let\'s level up!',
			'learn.quizSession.results.titles.getToWork.4' => 'Room to grow—give it another shot!',
			'learn.quizSession.results.titles.getToWork.5' => 'Half the battle is showing up!',
			'learn.quizSession.results.titles.getToWork.6' => 'Let\'s turn those misses into wins!',
			'learn.quizSession.results.titles.getToWork.7' => 'Review the notes and dive back in!',
			'learn.quizSession.results.titles.getToWork.8' => 'Every attempt makes it stick!',
			'learn.quizSession.results.titles.getToWork.9' => 'Keep pushing—you\'ve got this!',
			'learn.quizSession.results.titles.uhOh.0' => 'Uh oh...',
			'learn.quizSession.results.titles.uhOh.1' => 'Tough round—time for a quick refresher!',
			'learn.quizSession.results.titles.uhOh.2' => 'Don\'t sweat it—review and bounce back!',
			'learn.quizSession.results.titles.uhOh.3' => 'Everyone starts somewhere—let\'s study up!',
			'learn.quizSession.results.titles.uhOh.4' => 'A tricky set—revisit the material first!',
			'learn.quizSession.results.titles.uhOh.5' => 'Rough patch, strong comeback ahead!',
			'learn.quizSession.results.titles.uhOh.6' => 'Take a breather and review your notes!',
			'learn.quizSession.results.titles.uhOh.7' => 'Shake it off and try again!',
			'learn.quizSession.results.titles.uhOh.8' => 'More practice needed—you\'ll get there!',
			'learn.quizSession.results.titles.uhOh.9' => 'Let\'s revisit the basics together!',
			'settings.main.title' => _root.common.navigation.settings,
			'settings.main.data.section' => 'Data & Backup',
			'settings.main.data.exportAll.title' => 'Export pages & transcriptions',
			'settings.main.data.exportAll.description' => 'Download a ZIP archive of all scanned pages and their transcriptions',
			'settings.main.data.exportAll.empty' => 'Nothing to export yet',
			'settings.main.aiCredentials.section' => 'AI credentials',
			'settings.main.aiCredentials.title' => 'AI API token',
			'settings.main.aiCredentials.description' => 'Token used for transcription and quiz generation',
			'settings.main.aiCredentials.inputLabel' => 'AI API token',
			'settings.main.aiCredentials.customHelper' => 'Using saved token override',
			'settings.main.aiCredentials.envDefaultHelper' => 'Using default AI_TOKEN from environment',
			'settings.main.aiCredentials.savedSnack' => 'AI API token saved.',
			'settings.main.aiCredentials.showToken' => 'Show token',
			'settings.main.aiCredentials.hideToken' => 'Hide token',
			'settings.main.aiCredentials.undo' => 'Undo',
			'settings.main.aiCredentials.save' => 'Save',
			'settings.main.autoTranscribe.section' => 'Transcription',
			'settings.main.autoTranscribe.title' => 'Auto-transcribe scans',
			'settings.main.autoTranscribe.description' => 'Automatically extract text from newly scanned pages',
			'settings.main.autoTranscribe.modelLabel' => 'Transcription model',
			'settings.main.autoTranscribe.promptLabel' => 'Transcription prompt',
			'settings.main.quizGeneration.section' => 'Quiz generation',
			'settings.main.quizGeneration.description' => 'Question count, model, and prompt',
			'settings.main.quizGeneration.modelLabel' => 'Quiz generation model',
			'settings.main.quizGeneration.promptLabel' => 'Quiz generation prompt',
			'settings.main.prompt.readonlyHint' => 'Read-only',
			'settings.main.prompt.copy' => 'Copy prompt',
			'settings.main.prompt.copiedSnack' => 'Prompt copied to clipboard.',
			'settings.main.learn.section' => 'Learn',
			'settings.main.learn.srsSection' => 'Study & SRS flashcards',
			'settings.main.learn.srsDescription' => 'Daily goal and spaced-repetition intervals',
			'settings.main.learn.dailyGoal.title' => 'Daily question goal',
			'settings.main.learn.dailyGoal.description' => 'Target questions answered per day',
			'settings.main.learn.quizQuestionCount.title' => 'Questions per quiz',
			'settings.main.learn.quizQuestionCount.description' => 'Default number of questions generated per session',
			'settings.main.learn.srs.section' => 'Spaced repetition (SRS)',
			'settings.main.learn.srs.overview' => 'Schedules flashcard reviews at expanding intervals right before you are likely to forget them. Confirming any change immediately recalculates ease factors, intervals, and due dates across all existing cards.',
			'settings.main.learn.srs.confirmTitle' => 'Update all flashcards now?',
			'settings.main.learn.srs.confirmMessage' => 'This will immediately recalculate ease factors, intervals, and due dates for all existing flashcards in the database.',
			'settings.main.learn.srs.confirmAction' => 'Update live',
			'settings.main.learn.srs.liveUpdatedSnack' => ({required Object count}) => 'Updated ${count} flashcards in database.',
			'settings.main.learn.srs.startingEase.title' => 'Starting ease factor',
			'settings.main.learn.srs.startingEase.description' => 'Controls how quickly review intervals grow after a \'Good\' rating (130%–300%). Higher values space reviews further apart; lower values repeat cards more often.',
			'settings.main.learn.srs.graduatingInterval.title' => 'Graduating interval',
			'settings.main.learn.srs.graduatingInterval.description' => 'Number of days until a newly learned card returns for its first review after completing its initial learning steps.',
			'settings.main.learn.srs.intervalModifier.title' => 'Interval modifier',
			'settings.main.learn.srs.intervalModifier.description' => 'Global percentage multiplier applied to every review interval. Values below 100% increase review frequency; values above 100% reduce workload.',
			'settings.main.learn.srs.maxInterval.title' => 'Maximum interval',
			'settings.main.learn.srs.maxInterval.description' => 'Caps the maximum number of days a card can wait between reviews so mature cards still resurface periodically.',
			'settings.main.jobs.section' => 'Background jobs',
			'settings.main.jobs.title' => 'Job queue',
			'settings.main.jobs.description' => 'View active, failed, and completed background tasks',
			'settings.model.section' => 'Offline AI Model',
			'settings.model.name' => 'Qwen3-VL Handwriting Model',
			'settings.model.actions.resume' => 'Resume',
			'settings.model.actions.download' => 'Download',
			'settings.model.wifiOnly.title' => 'Download over Wi-Fi only',
			'settings.model.wifiOnly.description' => 'Avoid using mobile data for the large model files',
			'settings.model.status.checking' => 'Checking status...',
			'settings.model.status.complete' => ({required Object completed, required Object total}) => 'Downloaded (${completed}/${total} files)',
			'settings.model.status.inProgress' => ({required Object percent, required Object completed, required Object total}) => 'Downloading... ${percent}% (${completed}/${total})',
			'settings.model.status.partialOrPaused' => ({required Object percent, required Object completed, required Object total}) => 'Partially downloaded (${percent}% — ${completed}/${total} files)',
			'settings.model.status.notStarted' => 'Required for offline handwriting recognition',
			'settings.autoTranscribe.section' => 'Transcription',
			'settings.autoTranscribe.title' => 'Auto-transcribe new documents',
			'settings.autoTranscribe.description' => 'Start transcribing as soon as a scan is saved',
			'settings.learn.section' => 'Learn',
			'settings.learn.dailyGoal.title' => 'Daily goal',
			'settings.learn.dailyGoal.description' => 'Questions to answer each day',
			'settings.learn.quizQuestionCount.title' => 'Questions per generated quiz',
			'settings.learn.quizQuestionCount.description' => 'How many questions are written each time',
			'settings.jobs.title' => 'Background Jobs',
			'settings.jobs.filters.all' => 'All',
			'settings.jobs.filters.active' => 'Active',
			'settings.jobs.filters.failed' => 'Failed',
			'settings.jobs.filters.completed' => 'Completed',
			'settings.jobs.types.ocr' => 'Document Transcription',
			'settings.jobs.types.quizGeneration' => 'Quiz Generation',
			'settings.jobs.status.queued' => 'Waiting in queue',
			'settings.jobs.status.retrying' => ({required Object attempt, required Object max}) => 'Retrying (attempt ${attempt} of ${max})',
			'settings.jobs.status.running' => 'Running',
			'settings.jobs.status.succeeded' => 'Completed',
			'settings.jobs.status.dead' => 'Failed',
			'settings.jobs.status.cancelled' => 'Cancelled',
			'settings.jobs.quizSucceeded' => ({required Object created}) => '${created} questions created',
			'settings.jobs.actions.cancel' => 'Cancel',
			'settings.jobs.actions.retry' => 'Retry',
			'settings.jobs.actions.remove' => 'Remove',
			'settings.jobs.actions.clearFinished' => 'Clear finished',
			'settings.jobs.actions.copyError' => 'Copy error',
			'settings.jobs.actions.copiedError' => 'Error copied to clipboard',
			'settings.jobs.actions.showDetails' => 'Show details',
			'settings.jobs.actions.hideDetails' => 'Hide details',
			'settings.jobs.details.errorLabel' => 'Error',
			'settings.jobs.details.jobId' => 'Job ID',
			'settings.jobs.details.type' => 'Type',
			'settings.jobs.details.attempts' => 'Attempts',
			'settings.jobs.details.createdAt' => 'Created',
			'settings.jobs.details.updatedAt' => 'Updated',
			'settings.jobs.details.runAfter' => 'Scheduled for',
			'settings.jobs.details.elapsed' => 'Duration',
			'settings.jobs.details.payload' => 'Payload',
			'settings.jobs.empty.title' => 'No jobs here',
			'settings.jobs.empty.subtitle' => 'Transcription and quiz generation tasks will appear here.',
			_ => null,
		};
	}
}
