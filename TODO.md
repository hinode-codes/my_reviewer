# TODO

- [x] fix dependence of transcriptions to its jobs

- [x] do not rerender docs or groups for picking a source for generation where a question has already been generated from since it might get repeated.

- [x] quiz screen

- [x] flashcards screen

- playable sounds for correct answer and wrong answer

- [x] editing of deck (removing question, changing name, etc.)

- [x] a maintenance screen in learn for deleting or editing questions and answers manually.

- [x] manual adding or creation of questions to a deck.
- [x] filling up for adding manual questions, collapsible and scrollable answers/options chosen

- [x] choose category for question

- calendar to set dates for review, reminders, exam dates, etc.

- generate .txt instead of .md for transcription to be fed to quiz generator for more effectiveness and efficiency (exact replica of note by using spaces).

- [x] 2 attempts: flashcards, quizzes
- [x] questions/items must be shuffled unless an ongoing attempt exists
- [x] attempts can be reset, will be asked on attempting quiz or flashcard.
- [x] attempts should be shown below the play cards

- way to export deck, available in more options in deck profile/detail page

- show structure of json in settings, showing version of schema too.
- CHANGE above: show structure of json in

- [x] show points of improvement based on accumulation of attempts, avg correction per category, interval of attempts, per question, etc.
- ABOVE: no predictive analysis for now, just stats

- show guide for json import.

ui enhancement:

- [x] don't overflow bottom navbar in scanned docs image and transcription viewer

- [x] for quiz source picker, deets or texts must depend on what it's for: adding questions, creating a deck
- [x] match inkwell with dimensions of selection border in scanned documents grid
- [x] add button in appbar in learn main screen can be changed to a help icon that goes to documentation page

- [x] remove attempts with confirmation (for cleanup of storage)
- [x] remove deck attempts with confirmation (for cleanup of storage)
- bulk delete of questions in question bank
- [x] change how attempts are shown (deck and deck quizzes) to make it more scannable.

optional:

- [x] option to remove job on diff states in transcription view

## BIG

investigate whether sourceDocId from questions is populated properly, or is
the only last selected doc in list the one being used as the 'source' if more than one is selected for quiz generation?

scanning of doc (like questionnare or handout) para direkta generate quiz, di na store sa app.
