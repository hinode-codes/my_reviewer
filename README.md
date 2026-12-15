questions - the bank; everything else points at it
decks - title, origin, cover, optional source group
deck_questions - deckId, questionId, position (many-to-many)
attempts - one run of a deck in one mode
attempt_answers - one row per answered question in an attempt
question_categories- optional; or a nullable text column to start

Questions json format sample

```json
{
  "format": "my_reviewer.learn",
  "version": 1,
  "exportedAt": "2026-12-15T11:53:00.000Z",
  "decks": [
    {
      "name": "Cell Biology",
      "description": "Organelles and membrane transport",
      "cover": {
        "kind": "icon",
        "reference": "biotech"
      },
      "questions": [
        {
          "kind": "multipleChoice",
          "difficulty": "easy",
          "category": "Biology",
          "prompt": "Which organelle generates most of the cell's ATP?",
          "explanation": "Oxidative phosphorylation occurs along the inner mitochondrial membrane.",
          "options": [
            { "label": "Mitochondrion", "isCorrect": true },
            { "label": "Golgi apparatus", "isCorrect": false },
            { "label": "Smooth endoplasmic reticulum", "isCorrect": false },
            { "label": "Peroxisome", "isCorrect": false }
          ]
        },
        {
          "kind": "trueFalse",
          "difficulty": "medium",
          "category": "Biology",
          "prompt": "Facilitated diffusion requires direct ATP hydrolysis.",
          "explanation": "Facilitated diffusion moves solutes down their electrochemical gradient passively.",
          "options": [
            { "label": "True", "isCorrect": false },
            { "label": "False", "isCorrect": true }
          ]
        }
      ]
    }
  ],
  "questions": []
}
```
