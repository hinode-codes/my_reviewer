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
	late final Translations$docs$detail$en detail = Translations$docs$detail$en._(_root);
	late final Translations$docs$scan$en scan = Translations$docs$scan$en._(_root);
	late final Translations$docs$move$en move = Translations$docs$move$en._(_root);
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
}

// Path: settings
class Translations$settings$en {
	Translations$settings$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$settings$main$en main = Translations$settings$main$en._(_root);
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
}

// Path: common.export
class Translations$common$export$en {
	Translations$common$export$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$common$export$actions$en actions = Translations$common$export$actions$en._(_root);

	/// en: 'Saved {fileName}'
	String saved({required Object fileName}) => 'Saved ${fileName}';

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
}

// Path: settings.main
class Translations$settings$main$en {
	Translations$settings$main$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Settings'
	String get title => _root.common.navigation.settings;

	late final Translations$settings$main$model$en model = Translations$settings$main$model$en._(_root);
	late final Translations$settings$main$autoTranscribe$en autoTranscribe = Translations$settings$main$autoTranscribe$en._(_root);
}

// Path: common.export.actions
class Translations$common$export$actions$en {
	Translations$common$export$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Download'
	String get download => 'Download';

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

	/// en: 'Move page'
	String get page => 'Move page';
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

	/// en: 'View transcription'
	String get view => 'View transcription';

	/// en: 'View image'
	String get viewImage => 'View image';

	/// en: 'Re-transcribe page'
	String get retranscribe => 'Re-transcribe page';

	/// en: 'Add to Queue'
	String get start => 'Add to Queue';

	/// en: 'Go to Queue'
	String get goToQueue => 'Go to Queue';

	/// en: 'Retry Transcription'
	String get retry => 'Retry Transcription';

	/// en: 'Export or share'
	String get export => 'Export or share';

	/// en: 'Reading mode'
	String get readingMode => 'Reading mode';

	/// en: 'Exit reading mode'
	String get exitReadingMode => 'Exit reading mode';

	/// en: 'Transcribe again'
	String get transcribeAgain => 'Transcribe again';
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

	/// en: 'Transcribe this scanned page offline into editable Markdown.'
	String get message => 'Transcribe this scanned page offline into editable Markdown.';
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

// Path: settings.main.model
class Translations$settings$main$model$en {
	Translations$settings$main$model$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Offline AI Model'
	String get section => 'Offline AI Model';

	/// en: 'Qwen3-VL Handwriting Model'
	String get name => 'Qwen3-VL Handwriting Model';

	late final Translations$settings$main$model$actions$en actions = Translations$settings$main$model$actions$en._(_root);
	late final Translations$settings$main$model$wifiOnly$en wifiOnly = Translations$settings$main$model$wifiOnly$en._(_root);
	late final Translations$settings$main$model$status$en status = Translations$settings$main$model$status$en._(_root);
}

// Path: settings.main.autoTranscribe
class Translations$settings$main$autoTranscribe$en {
	Translations$settings$main$autoTranscribe$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transcription'
	String get section => 'Transcription';

	/// en: 'Auto-transcribe new documents'
	String get title => 'Auto-transcribe new documents';

	/// en: 'Start transcribing as soon as a scan is saved'
	String get description => 'Start transcribing as soon as a scan is saved';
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

// Path: docs.scan.dialogs.discard
class Translations$docs$scan$dialogs$discard$en {
	Translations$docs$scan$dialogs$discard$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Exiting Document Scanner'
	String get title => 'Exiting Document Scanner';

	/// en: 'Unsaved documents are about to be discarded. Are you sure you want to continue? You can save them before exiting.'
	String get message => 'Unsaved documents are about to be discarded. Are you sure you want to continue? You can save them before exiting.';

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

// Path: settings.main.model.actions
class Translations$settings$main$model$actions$en {
	Translations$settings$main$model$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Resume'
	String get resume => 'Resume';

	/// en: 'Download'
	String get download => 'Download';
}

// Path: settings.main.model.wifiOnly
class Translations$settings$main$model$wifiOnly$en {
	Translations$settings$main$model$wifiOnly$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Download over Wi-Fi only'
	String get title => 'Download over Wi-Fi only';

	/// en: 'Avoid using mobile data for the large model files'
	String get description => 'Avoid using mobile data for the large model files';
}

// Path: settings.main.model.status
class Translations$settings$main$model$status$en {
	Translations$settings$main$model$status$en._(this._root);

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

// Path: docs.scan.dialogs.discard.actions
class Translations$docs$scan$dialogs$discard$actions$en {
	Translations$docs$scan$dialogs$discard$actions$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Exit & Discard'
	String get confirm => 'Exit & Discard';

	/// en: 'Save & Exit'
	String get save => 'Save & Exit';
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
			'common.export.actions.download' => 'Download',
			'common.export.actions.copy' => 'Copy text',
			'common.export.actions.share' => 'Share via...',
			'common.export.saved' => ({required Object fileName}) => 'Saved ${fileName}',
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
			'docs.main.status.documentCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No documents', one: '${n} document', other: '${n} documents', ), 
			'docs.main.empty.message' => 'No documents found. Tap the button below to scan a document.',
			'docs.main.errors.snapshot' => ({required Object error}) => 'Snapshot error: ${error}',
			'docs.detail.actions.edit' => 'Edit Group',
			'docs.detail.tooltips.edit' => 'Edit this document group',
			'docs.detail.empty.message' => 'No documents found in this group.',
			'docs.scan.title' => 'Scan Document',
			'docs.scan.empty.message' => 'No documents captured.',
			'docs.scan.empty.action' => 'Scan new documents',
			'docs.scan.dialogs.discard.title' => 'Exiting Document Scanner',
			'docs.scan.dialogs.discard.message' => 'Unsaved documents are about to be discarded. Are you sure you want to continue? You can save them before exiting.',
			'docs.scan.dialogs.discard.actions.confirm' => 'Exit & Discard',
			'docs.scan.dialogs.discard.actions.save' => 'Save & Exit',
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
			'docs.move.tooltips.page' => 'Move page',
			'docs.move.sheet.title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Move page to…', other: 'Move ${n} pages to…', ), 
			'docs.move.sheet.empty' => 'There are no other groups to move to.',
			'docs.move.errors.transcribing' => 'A selected page is being transcribed. Try again when it finishes.',
			'docs.move.dialogs.confirm.title' => ({required Object group}) => 'Move to “${group}”?',
			'docs.move.dialogs.confirm.message' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'This page and its transcription move to the group. If it was the last page, the old group is deleted.', other: 'These ${n} pages and their transcriptions move to the group. If no pages are left, the old group is deleted.', ), 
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
			'docs.transcription.actions.view' => 'View transcription',
			'docs.transcription.actions.viewImage' => 'View image',
			'docs.transcription.actions.retranscribe' => 'Re-transcribe page',
			'docs.transcription.actions.start' => 'Add to Queue',
			'docs.transcription.actions.goToQueue' => 'Go to Queue',
			'docs.transcription.actions.retry' => 'Retry Transcription',
			'docs.transcription.actions.export' => 'Export or share',
			'docs.transcription.actions.readingMode' => 'Reading mode',
			'docs.transcription.actions.exitReadingMode' => 'Exit reading mode',
			'docs.transcription.actions.transcribeAgain' => 'Transcribe again',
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
			'docs.transcription.empty.message' => 'Transcribe this scanned page offline into editable Markdown.',
			'docs.transcription.errors.failedTitle' => 'Transcription Failed',
			'docs.transcription.errors.failedToLoadView' => 'Failed to load this transcription.',
			'docs.transcription.stats.wordCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} word', other: '${n} words', ), 
			'docs.transcription.stats.readTime' => ({required int seconds}) => '~${seconds}s read',
			'docs.transcription.stats.transcribeTime' => ({required int seconds}) => 'Transcribed in ${seconds}s',
			'jobs.transcription.title' => 'Transcribing documents',
			'jobs.transcription.message' => 'Turning scanned documents into readable text.',
			'learn.main.title' => _root.common.navigation.learn,
			'settings.main.title' => _root.common.navigation.settings,
			'settings.main.model.section' => 'Offline AI Model',
			'settings.main.model.name' => 'Qwen3-VL Handwriting Model',
			'settings.main.model.actions.resume' => 'Resume',
			'settings.main.model.actions.download' => 'Download',
			'settings.main.model.wifiOnly.title' => 'Download over Wi-Fi only',
			'settings.main.model.wifiOnly.description' => 'Avoid using mobile data for the large model files',
			'settings.main.model.status.checking' => 'Checking status...',
			'settings.main.model.status.complete' => ({required Object completed, required Object total}) => 'Downloaded (${completed}/${total} files)',
			'settings.main.model.status.inProgress' => ({required Object percent, required Object completed, required Object total}) => 'Downloading... ${percent}% (${completed}/${total})',
			'settings.main.model.status.partialOrPaused' => ({required Object percent, required Object completed, required Object total}) => 'Partially downloaded (${percent}% — ${completed}/${total} files)',
			'settings.main.model.status.notStarted' => 'Required for offline handwriting recognition',
			'settings.main.autoTranscribe.section' => 'Transcription',
			'settings.main.autoTranscribe.title' => 'Auto-transcribe new documents',
			'settings.main.autoTranscribe.description' => 'Start transcribing as soon as a scan is saved',
			_ => null,
		};
	}
}
