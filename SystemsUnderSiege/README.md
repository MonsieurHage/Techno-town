# IGCSE Computing: Systems Under Siege

A browser-based first-person educational game for **Cambridge IGCSE Computer Science 0478
(2026–2028)**. The facility is under attack by rogue maintenance robots and corrupted programs.
You restore each system with a non-lethal **Logic Pulse**, then solve checkpoint questions at
glowing consoles. Learning is the gameplay: correct reasoning powers the facility.

Built in **Godot 4 / GDScript** with the **GL Compatibility** renderer. All 3D meshes, materials,
icons and sounds are generated in code or drawn as SVG. No external or unlicensed assets are used.
There is no violence, blood or lethal combat: units simply switch off.

## Current status

The campaign project is implemented in Godot 4. This revision expands the learning path and
brightens the facility. The changes in this revision have not yet been run in Godot:

- 10 missions, one for each syllabus area, with an illustrated study guide before each mission.
- 3 consoles and 12 checkpoint questions per mission (120 in total); every question must be
  answered correctly to restore all three consoles and complete the module.
- Six question types: multiple choice, typed answer, matching, truth/trace table, Python repair
  and SQL query.
- Guest progress, cloud accounts, XP/levels, score, badges, topic mastery, assessment history,
  accessibility settings and optional pseudonymous leaderboard.
- Procedural first-person facility, drones, pulse tool, HUD, radar, briefings, pause, results and
  menus.

Cloud accounts are optional. **Guest mode works with no setup.** To enable accounts you must
provide a Supabase project URL and public anon key and run the supplied SQL — see
`backend/SETUP_GUIDE.md` and the "Still required" section below.

## Launch in the Godot editor

1. Install Godot **4.5 or newer** (tested with 4.7.2 stable).
2. Open this folder as a project: `SystemsUnderSiege/project.godot`.
3. Press **F6** or run `res://main.tscn`.
4. On the title screen choose **PLAY AS GUEST** for local play, or **CLOUD ACCOUNT** to sign in.
5. Press **ENABLE AUDIO** once if you want sound. Browsers require a user gesture before audio.

### Controls

| Input | Action |
|---|---|
| WASD | Move |
| Mouse | Look |
| Shift | Sprint |
| Ctrl | Crouch |
| Space | Jump |
| F | Torch |
| E or left click on a console | Activate console |
| Left click | Fire Logic Pulse at a rogue unit or console |
| H | Hint reminder |
| Esc | Pause / quick accessibility options |

Inside a learning console, click an answer card to select it, or use **Tab** / **arrow keys** to
move focus and **Space** to select. Press **Enter** to check the answer, or click **CHECK ANSWER**.
The selected card shows a green tick and its text is prefixed with `✓`.

The main menu includes **QUIT GAME** and the pause menu includes **QUIT TO MAIN MENU**. Both ask
for confirmation and save progress first. In a browser, the game cannot close the tab for you;
after **SAVE AND QUIT** it displays a clear message telling you that you can close the tab.

## How play works

1. Open **STUDY MODULE** on the mission card and review the illustrated guide and worked example.
2. Start the mission and read its briefing.
3. Disable the drifting maintenance units with the Logic Pulse. They only drain your stability
   field; running out returns you to the entry checkpoint.
4. Walk to each glowing console, look at it and press **E** (or hit it with a pulse).
5. Answer four questions at each console, twelve questions in total. Wrong answers give a hint
   and an explanation after a second attempt; retry until all three consoles are restored.
6. Enter the green debrief portal, then review XP, badges and topic mastery.

XP is awarded for first-time correct answers and for improvement after a mistake. Score rewards
accuracy. Badges reward completion, first attempts, recovery after errors and full-system mastery.

## Syllabus coverage

| Area | Mission | Main learning |
|---|---|---|
| 1 Data Representation | The Binary Gate | denary, binary, hexadecimal, images, sound, compression |
| 2 Data Transmission | Signal Relay | packets, switching, parity, ARQ, encryption |
| 3 Hardware | CPU Core | CPU registers, performance, sensors, storage |
| 4 Software | Boot Sequence | system/application software, interrupts, translators, IDE |
| 5 The Internet and Its Uses | Web Gateway | URLs, DNS, cookies, blockchain, cyber security |
| 6 Automated and Emerging Technologies | Automation Lab | sensors/actuators, robots, expert systems, machine learning |
| 7 Algorithm Design and Problem-Solving | Drone Path | trace tables, standard methods, test data |
| 8 Programming | Python Lab | variables, selection, iteration, debugging, maintainability |
| 9 Databases | Record Vault | data types, primary keys, SELECT, WHERE, ORDER BY, COUNT |
| 10 Boolean Logic | Logic Shield | gates, truth tables and expressions |

The mission map shows these numbers in order, unlocks each mission only after the previous one is
complete, and lets players replay any unlocked mission. Study guides are available for every topic,
including locked missions. The environment uses brighter ambient and ceiling lighting while keeping
its cyan/magenta science-fiction palette.

See `docs/syllabus_map.md` for the complete mission → station → question → objective index.
Question content is stored separately in `data/questions.json`; illustrated course content is in
`data/lessons.json`. Both files can be edited without changing GDScript;
see `docs/teacher_guide.md`. Use `docs/acceptance_checklist.md` to verify text size, mission order
and the quit flow before publishing.

The 0478 Paper 2 expects pseudocode. Python snippets in Mission 8 are deliberate practice for
the same logic; Python syntax is only required in the 15-mark scenario question. The SQL tasks use
only the documented subset: `SELECT`, `FROM`, `WHERE`, `ORDER BY`, `SUM`, `COUNT`, `AND`, `OR`.

## Browser export

`export_presets.cfg` already defines a **Web** preset using GL Compatibility.

1. In Godot: **Project → Export → Web → Export Project**.
2. Choose `builds/web/index.html`.
3. Serve the folder over HTTP/HTTPS. For example:
   ```powershell
   cd builds/web
   python -m http.server 8080
   ```
   Then open `http://localhost:8080`.
4. For deployment, host on HTTPS. Browsers block HTTP requests from an `https://` page to an
   insecure endpoint, and block cloud calls from a non-HTTPS remote host.

Command-line export (requires installed Web export templates):

```powershell
& "C:\path\to\Godot_v4.7.2-stable_win64.exe" --headless --path "SystemsUnderSiege" `
  --export-release "Web" "builds/web/index.html"
```

No C#, UDP, native networking, native-only plugins or external assets are used. `HTTPRequest`
is the only network API, so the project stays web-compatible.

## Cloud accounts

The client uses Supabase Auth and Postgres through `HTTPRequest`. Only the project URL and the
**public anon key** live in `data/supabase_config.json`. There is no service-role key or admin
secret in the client. Row-level security limits every user to their own profile and answers.

To enable accounts:

1. Follow `backend/SETUP_GUIDE.md`.
2. Run `backend/supabase_schema.sql` in the Supabase SQL Editor.
3. Fill in `data/supabase_config.json` using `data/supabase_config.example.json`.
4. Re-export the Web build.

Guest and account data are kept in separate local files:

- `user://systems_under_siege_guest.json`
- `user://systems_under_siege_account_cache.json`

If cloud configuration is missing, the Cloud Account screen states exactly what to configure and
guest play remains complete. Network calls are asynchronous with a 20-second timeout; failed or
expired sessions show English messages and never freeze gameplay.

The public leaderboard is **off by default**. Players must opt in and choose a pseudonym; only
the pseudonym, score and level are visible. There is no chat and no unnecessary personal data.

## Accessibility

Mouse sensitivity, invert Y, master/music/SFX volume, subtitles, high contrast, large text,
reduced motion and shape symbols are configurable. Every answer option has a distinct shape as
well as a colour. The HUD, radar and prompts keep a consistent high-contrast sci-fi style.

## Project structure

```text
SystemsUnderSiege/
├─ main.tscn                 Root scene
├─ project.godot             Autoloads, display and GL Compatibility settings
├─ export_presets.cfg        Web export preset
├─ data/                     Editable lessons, questions, missions and cloud config
├─ scripts/
│  ├─ main.gd                World/UI coordinator
│  ├─ autoload/              Progress, Content, Audio, Cloud
│  ├─ world/                 Procedural facility, player, drones, pulse
│  └─ ui/                    Menus, HUD, challenge panel, theme, backdrop
├─ backend/                  Supabase schema, migration and setup guide
└─ docs/                     Syllabus map and teacher guide
```

## Validation record

The checks below were recorded for the supplied archive before the study guides, expanded question
bank and lighting changes in this revision. Those earlier checks do not validate the new changes;
run the Godot editor import and browser build before publishing this revision. The updated source
archive does not include the old browser bundle, which would not contain these changes.

- Godot 4.7.2 headless editor import: no parse or compile errors.
- Headless smoke run: title, mission start, all menu screens, results screen, all six challenge
  question types, mission return, and content validation.
- Content validation: 60/60 questions accept their canonical answer; 10/10 missions reference
  valid stations and questions.
- Interface verification: 15% text scale with a 14 px minimum, Large text option, exact 1–10
  mission order, both quit confirmations, save-and-return flow and exit message.
- Interaction verification: pressing **E** near a console opens the challenge, the portal shows
  the results screen, and both facility signals are connected at mission start.
- Answer selection verification: mouse click selects a card and shows `✓`; Tab and arrow keys
  move focus, Space selects, Enter submits the selected answer, and **CHECK ANSWER** reports a
  clear message when nothing is selected. Verified in the real browser build.
- Web export: `--export-release "Web" "builds/web/index.html"` completed successfully. The
  generated browser build is in `builds/web/`.

## Still required from you

No code work remains for a guest-only build. For cloud saves and accounts you must provide:

1. A Supabase project **URL** beginning with `https://`.
2. A Supabase **public anon key**.
3. One execution of `backend/supabase_schema.sql` in that project.
4. Email provider settings for your deployment.
5. HTTPS hosting for the exported Web game.

Until those five items are supplied, the game correctly reports that cloud accounts are not
configured and runs fully in guest mode.

## Credits

Design, code, procedural art and audio created for this project. Syllabus references are based on
the official Cambridge IGCSE Computer Science 0478 2026–2028 syllabus and syllabus update.
Teaching documents supplied with the project were used only for topic context; no third-party
game assets were copied.
