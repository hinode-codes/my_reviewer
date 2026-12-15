# TODO

- [ ] use svg renderer so transcription view stays faithful
      to the handwriting note.
- [ ] quiz generator
- [ ] quiz-like ui
- [ ] flashcards

Quiz Learn

Behaviour to know about

- Day attribution: an attempt counts for the day it started, so one that runs past midnight stays on its start day.
- Goal history: past days' rings use today's goal, because the goal isn't stored per day. If you want history to keep the goal it had at the time, that needs a small daily_goal_history table.
- Skipped answers: they never count toward activity or streaks.
- Deleted questions and decks: deleting one keeps its attempt history and streak days. Only per-question and per-category insights lose the deleted question.

Still to do

- Repositories: they generate ids, build dedupeKey (normalized prompt plus options), start attempts with QuizDay.utcOffsetMinutes, and compose questions with options.
- Import and export: parser and validator.
- Generation job.
- Controllers and UI.
- Screens
- Routes
