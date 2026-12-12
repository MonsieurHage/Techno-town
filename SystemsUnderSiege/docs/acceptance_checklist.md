# Acceptance checklist

Use this checklist before publishing a build. Every item is written as a test that can be
performed in the running game.

## Readable interface text

- [ ] Menu headings are visibly larger than body text, but about 15% smaller than the original
      design sizes.
- [ ] Body text, HUD labels, subtitles, notifications and captions are all at least **14 px** on
      a 1280×720 desktop window.
- [ ] The hierarchy is clear: screen title > section heading > body text > caption, and buttons
      use their own readable size.
- [ ] In **Settings & Accessibility → Large text**, enabling the option increases every UI text
      size, including buttons and HUD labels, and disabling it restores the smaller sizes.
- [ ] Long text wraps inside panels and does not overlap buttons or leave the screen.

## Campaign order and unlocking

- [ ] **Mission Map** lists missions in exactly this order:
      1. Data Representation
      2. Data Transmission
      3. Hardware
      4. Software
      5. The Internet and Its Uses
      6. Automated and Emerging Technologies
      7. Algorithm Design and Problem-Solving
      8. Programming
      9. Databases
      10. Boolean Logic
- [ ] Each mission card shows its number (`MISSION 1` … `MISSION 10`) and the numbered topic name.
- [ ] A fresh guest profile can start only mission 1; missions 2–10 show `LOCKED`.
- [ ] Completing a mission unlocks exactly the next mission in the list.
- [ ] Every unlocked mission can be replayed at any time; the button reads `REPLAY MISSION`
      after completion and never removes progress.

## Study guides and module checks

- [ ] Every mission card, including locked missions, has a working `STUDY MODULE` button.
- [ ] Each guide displays the correct topic name, an original labelled diagram, a caption,
      four core ideas and a worked example.
- [ ] The guide can be opened before starting a mission and can be revisited from the mission map.
- [ ] Each module has 12 distinct questions in the bank, four attached to each of its three consoles.
- [ ] A console remains incomplete until all four questions have been answered correctly.
- [ ] A mission cannot be completed until all 12 module questions have been answered correctly.
- [ ] Wrong answers show a useful hint and allow retry; explanations appear after repeated mistakes.
- [ ] Every question has an accurate answer, hint, explanation and syllabus objective.

## Facility visibility

- [ ] The corridor, floor, consoles and drones are clearly visible without relying on the flashlight.
- [ ] The brighter ambient light and ceiling lights preserve the cyan/magenta sci-fi style and do not
      wash out emissive signs or UI text.
- [ ] The scene remains readable at the start of all ten missions and at the far end of the corridor.

## Console interaction

- [ ] Walking up to a glowing console and pressing **E** opens its challenge panel.
- [ ] Firing the Logic Pulse at a console also opens its challenge panel.
- [ ] A restored console displays `ONLINE`; restoring all three opens the debrief portal.
- [ ] Entering the debrief portal shows the results screen with the mission score and new badges.

## Answer selection

- [ ] Clicking an answer card selects it and adds a green `✓` prefix while the card stays green.
- [ ] Clicking a different answer card clears the previous selection; only one card is selected.
- [ ] Decorative labels, headings and panels never block a click on an answer card.
- [ ] **CHECK ANSWER** uses the selected card and provides feedback based on that answer.
- [ ] Pressing **CHECK ANSWER** with no selection shows:
      “Select an answer card first, then press Check answer or Enter.”
- [ ] **Tab** and **arrow keys** move focus between answer cards; **Space** selects the focused
      card; **Enter** checks the answer.
- [ ] The mouse and keyboard behaviour above works in the exported Web build, not only in the
      Godot editor.

## Quit flow

- [ ] The main menu has a clearly visible **QUIT GAME** button.
- [ ] Pressing **QUIT GAME** opens an English confirmation with **CANCEL** and **SAVE AND QUIT**.
- [ ] **CANCEL** returns to the main menu without changing saved data.
- [ ] **SAVE AND QUIT** saves progress locally, then shows **PROGRESS SAVED** and the message
      “You can now close the browser tab. Your progress was saved and will be here when you
      return.” in a browser build. In a desktop build the same flow closes the game after the
      message is shown.
- [ ] The browser build does not appear broken: it never relies on the browser allowing the game
      to close its own tab.
- [ ] The pause menu has a clearly visible **QUIT TO MAIN MENU** button.
- [ ] Pressing **QUIT TO MAIN MENU** opens an English confirmation with **CANCEL** and
      **SAVE AND RETURN**.
- [ ] **SAVE AND RETURN** saves progress and returns to the main menu; no saved file is deleted.
- [ ] Reopening the game after either quit flow restores XP, level, score, unlocked missions,
      badges, topic mastery, assessment history and accessibility settings.

## Automated validation

- [ ] Godot 4.5+ headless editor scan reports no script errors.
- [ ] Headless runtime and Web export complete with exit code 0.
- [ ] All 60 checkpoint questions accept their canonical answers.
