# Teacher guide

All player-facing text, learning objectives, questions, missions and badges are stored as JSON
in `data/`. You can edit the game's teaching content without changing GDScript, then re-export
the Web build.

## Files you can edit

| File | What it controls |
|---|---|
| `data/topics.json` | The ten syllabus areas, their short names, symbols, colours and descriptions. |
| `data/missions.json` | Mission titles, briefings, objectives, drone counts and which questions belong to each console. |
| `data/questions.json` | Every checkpoint question, answer, hint, explanation, XP and score award. |
| `data/lessons.json` | Illustrated study guide text, diagram labels, core ideas and worked examples for each topic. |
| `data/badges.json` | Badge names, symbols, descriptions and the condition ID checked by `Progress`. |
| `data/supabase_config.json` | Cloud URL and public anon key only. Leave empty for guest-only play. |

`docs/syllabus_map.md` is a generated, human-readable index of missions and questions. Regenerate
it after changing content by following the mapping in the file: each mission lists its stations,
and each station lists question IDs.

## Question types

The challenge panel supports six question types. Set `"type"` in the question object.

### `mcq`

```json
{
  "id": "q001",
  "type": "mcq",
  "prompt": "Which pattern is denary 13 in 8-bit binary?",
  "context": "Optional extra guidance.",
  "options": [
    {"id": "A", "text": "00001101", "symbol": "◇"},
    {"id": "B", "text": "00001011", "symbol": "□"}
  ],
  "answer": "A",
  "hint": "13 = 8 + 4 + 1.",
  "explanation": "13 is 8 + 4 + 1, so the answer is 00001101.",
  "xp": 20,
  "score": 25
}
```

Use the `symbol` field so the correct option is never identified by colour alone.

## Module length and completion

Each of the ten modules contains 12 questions, with four questions at each of its three consoles.
The player must answer all 12 correctly to restore the module. Incorrect answers provide a hint;
after a second attempt the explanation is also shown. Players may retry without a fail state.

When adding or replacing content, keep each module at 12 or more distinct questions and distribute
questions across its learning objectives. Update the console question IDs in `data/missions.json`.

## Illustrated study guides

Each mission card opens a study guide, including for locked missions. A guide contains a visual
process model, a short caption, four core ideas and a worked example. The diagram is rendered from
the `diagram` array as connected labelled panels; keep labels short enough to fit on screen. Use
English for all learner-facing content. Avoid placing the exact answer to every checkpoint question
verbatim in the guide; teach the method and concept instead.

### `input`

Use `"answers"` with one or more accepted strings. Answers are compared after trimming,
lowercasing and collapsing repeated spaces. Semicolons are removed, so both `binary` and
`binary;` are accepted.

### `code` and `sql`

These use the same `"answers"` list as `input`. Add an optional `"starter"` string to show the
starting snippet. The panel gives the player a multi-line text box.

Remember: Cambridge 0478 Paper 2 expects **pseudocode**. Python snippets in this game practise
the same logic and are permitted as teaching practice, but Python syntax is only required in the
15-mark scenario question. When writing new exam-style tasks, prefer pseudocode unless the task
is explicitly a Python practice activity.

### `match`

Provide `"pairs"` with `left` and `right` strings. The player selects a right-hand answer for
each left-hand item from a dropdown. Symbols are added automatically.

### `truth`

Provide `"columns"` and `"rows"`. Each row has an `"inputs"` array and an `"answer"`. The player
fills only the output column. This is used for trace tables and logic truth tables.

## Retry and feedback rules

- A wrong answer never ends the mission.
- The first wrong attempt shows the `hint`.
- Later wrong attempts also show the `explanation`, then the player can try again.
- Correct answers show the explanation immediately before the player continues.
- XP is awarded for an improvement over the player's previous best quality for that question:
  first-attempt correct = full award, later correct = 60%, repeated equal or worse = no new XP.
  This rewards understanding and improvement rather than repeated guessing.

## Adding a question

1. Add a unique `"id"` such as `q061`.
2. Set `"topic"` to an ID from `topics.json`.
3. Write a precise `"objective"` that matches the 0478 syllabus.
4. Add the ID to a station's `"questions"` array in `missions.json`.
5. Launch the game, open that console and test both a correct and a wrong answer.
6. Update `docs/syllabus_map.md` with the new mapping.

If a station has no valid questions, the console is restored automatically and the game writes
a warning to the output log. If a question answer does not validate, check the type and answer
fields above.

## Adding a mission

Use `missions.json`. A mission needs a unique `id`, a `number`, a `topic` ID, a `title`, a `zone`,
a `difficulty`, briefing lines, objectives, a `drone_count` and up to three stations. The 3D
facility is parametric: the same scene builds every mission from this data. Adding a fourth
station is possible but the current layout is tuned for three.

## Accessibility

- Every choice has a shape symbol as well as a colour.
- Settings include high contrast, large text, reduced motion, subtitles, invert Y and mouse
  sensitivity.
- The Logic Pulse is non-lethal and all effects are abstract light and shape bursts.
- Stability depletion returns the player to the entry checkpoint; nothing graphic happens.

## Checking your edits

Open Godot 4.5+ and run the project. The editor report should contain no script errors.
For a quick headless check:

```powershell
& "C:\path\to\Godot_v4.7.2-stable_win64.exe" --headless --path "SystemsUnderSiege" --editor --quit
```

To check every question has a working canonical answer, use the validation logic in
`Content.check_answer` or the temporary smoke test pattern described in `README.md`.
