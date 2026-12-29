# UX playbook: interface and accessibility

## What good looks like

The player always knows what they can do, what just happened and how to go back. Every important state reaches them through more than one sense, on every input and at the smallest screen. The interface shows the simulation's real state, never its own guess. Accessibility is part of "done", not a later pass: a map that color-blind players cannot read is an unfinished map [7]. Claims about how it feels come from watching players, not from the file.

## Principles

1. **Say it twice, in different ways.** Color, sound and motion each fail for someone, or for anyone on a muted phone in sunlight. Give each critical cue at least two of: shape, text, position, sound, vibration. Then remove sound and color and check what is left [3][7][17].
2. **Judge color by lightness, not hue.** Contrast measures luminance, so a red and a green can look different and still be nearly identical in grayscale. Compute the ratio between the two *states*, not only against the background, and add a shape or word anyway [1][3].
3. **Show the game's state, never a copy of it.** A second timer drifts, and carries on while the game is paused. Read the value the rules use, each frame or on its event. This is a studio rule; it serves the usability pillar of visible system status [23].
4. **Every screen has a way in and a way out on every input.** Set the first focus in code or a gamepad does nothing. Map B and Escape to back everywhere. Check that focus can leave each control with the input that entered it [8][9][10][17].
5. **Focus must be unmistakable.** On a gamepad it is the cursor. Keep one visible focus mark on screen at all times, with 3:1 contrast, not on a timer [2][6][8].
6. **Design for the smallest screen and the largest text first.** Cues hidden at a small size are cues removed. When space runs out, cut decoration before meaning. Scale from a base size with anchors, then test both shapes of phone [11][12].
7. **Make touch targets thumb sized.** Aim for about 48 CSS px with 8 px between. 24 px is a legal floor, not a goal. Grow the hit area, not always the picture [4][14].
8. **Answer every input at once.** Around 0.1 s is the usual limit for feeling immediate. Rejected actions need an answer too, one that differs from success [23][25].
9. **Offer options, and offer them before play.** Remapping, separate volumes, subtitles, text size, reduced motion. Holds need a press or toggle alternative. Save the settings [7][17][19].
10. **Keep flashing and big motion out by default.** Turning a flash off after it has hurt someone is too late. Honor the reduced motion setting for anything not essential [5][13][16].
11. **Prototype cheaply, and expect to throw most of it away.** Deathloop reworked how it teaches the game after each round of player tests, and each fix exposed the next problem [29]. Test paper or gray boxes before polish.
12. **Fix, then retest, between players.** In the RITE method, when the problem and its fix are both clear, the team changes it before the next player [21]. Small rounds beat one big late test [20][24].
13. **Every box must earn its place.** Try the information first with no container or on an existing object. A material is one object with a maker, a light and a job. Put detail in one place; keep the rest quiet [33][34].

## Workflow

1. **List player goals.** Output: a table of goal, action, visible answer, audible answer, way back. Move on when no cell is empty.
2. **Map states and events.** Output: for each state, the exact field or event it is read from. Move on when the interface owns no timers or rules.
3. **Draw the screen graph.** Output: screens, first focus, neighbors, back action for keyboard, gamepad and touch. Move on when a walk of the graph reaches every control and returns to play from every screen.
4. **Twelve thumbnails** of one screen in three values, differing in idea, not material; choose one. **Then gray box it at the smallest screen.** Output: layout at 360x640 and 640x360 with 100% and 200% text. Move on when nothing critical is hidden, covered or cut.
5. **Style frame.** Output: one screen painted beside an approved picture, then colors and sizes with computed ratios. Move on when the owner approves it and the checks pass.
6. **Bind it to the game.** Output: working interface. Move on when pause, restart, failure and tab switching all show the true state.
7. **Remove a channel.** Output: one pass each for no sound, grayscale, no motion, keyboard only, gamepad only, touch only. Move on when the player can still tell readiness and get back in all six.
8. **Hand to QA and to players.** Output: the evidence, plus a list of what only a player can confirm. Watch before you explain, and write what they did apart from what they said.

## Quality checks

| Check | Number | Applies to |
|---|---|---|
| Text contrast | 4.5:1; 3:1 for large text. No rounding: 4.48 fails | Web standard [1]; console guidance adds 7:1 for a high contrast mode [17] |
| Controls, state marks, focus | 3:1 against what touches them. No rounding | Web standard [2] |
| Text over a moving scene | Measure the worst background, or add a solid plate | [17] |
| Touch target | At least 24x24 CSS px, or 24 px circles that do not overlap; aim for 48 | [4][14] |
| Text height | About 26 px at 1080p on a TV, 18 px on a PC | Guidance, not law [12][17] |
| Subtitles | About 40 characters a line, two lines, speaker named | Sources give 37 to 40 [7][17][18][28] |
| Flashing | Never above 3 in one second | [5][7][13] |
| Back | Every screen returns to play on each input | [8][17] |

More on measuring: `topics/measuring.md`.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| "Ready" shows but the action is refused | Interface timer, not the rule's state | Read the rule's own value |
| Gamepad does nothing in a menu | No first focus, or browser has not seen a button press yet | Set focus in code; ask for a button press [10][15] |
| Player stuck in settings | A slider eats left and right, or no back binding | Stack controls vertically; bind B and Escape [8] |
| Cue fine on desktop, lost on a phone | Label hidden by a small screen rule | Keep the label, drop decoration |
| A menu closes by itself | Play key still held when the menu took focus | Ignore repeated key events; need a fresh press |
| Passes contrast, still hard to read | Thin or small type | Heavier weight, larger size, more contrast than the minimum [1] |
| Players miss a mechanic | It was told, not shown at the moment of need | Move the hint to first use, then watch again |

## Where experts disagree

- **HUD on screen, or information inside the world?** World-based displays feel richer, but study results are mixed: some information, such as health, reads better on a plain HUD [26]. Choose by how fast and how often it must be read. Urgent and frequent goes on the HUD.
- **Follow a standard, or design for people?** Ratios are checkable, but Microsoft says its Xbox guidelines are not a compliance checklist [17]. Use numbers to block bad work and disabled players to approve good work. Naughty Dog brought in consultants early and kept them testing [20].
- **How many options?** Many options serve more people and cost time to test. Start with good defaults, then the basic set in principle 9, then presets [19][20].
- **Fix after one player, or wait for a pattern?** RITE says fix obvious ones now [21]. If the cause is unclear or the change is large, wait for more players.

## Working as an agent

**Alone, with files:** compute contrast from hex values, walk the screen graph, find timers and hidden labels, check target sizes, compare copy with real behavior, write tests for state binding.

**Needs a tool or QA:** real layout, text at 200%, focus on a real gamepad, contrast over a moving scene, flashing. Say "computed from the stylesheet", not "looks clear".

**Only a person can judge:** whether a cue is noticed under pressure, whether a menu feels calm, whether an option truly helps the player it is for. Never write "accessible" as a finding. Write which checks passed and who has not tried it.

**Browser notes:** gamepads appear only after a button is pressed and must be polled each frame [15]. Use `prefers-reduced-motion` and `pointer: coarse`. Canvas has no focus or text for assistive tools, so build menus and key status in HTML.

## Study next

1. How do action games show readiness at the point of attention instead of the screen edge?
2. What is the smallest useful remapping screen for a browser game?
3. When do vibration patterns work as a second channel on phones?
4. How should canvas games report events to screen readers without flooding them?
