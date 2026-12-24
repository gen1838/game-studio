# Animation playbook: motion, hit timing, rigs and effects

## What good looks like

Every press gets a visible answer at once. What looks like a hit is a hit, on the same tick. Each attack can be read, answered and remembered from its poses alone. Weight comes from strong poses, uneven timing and recovery, not from making the player wait. Effects point at the action and leave. The numbers behind it are written down, so anyone can retime a move without guessing.

## Principles

1. **The rules own time. The clip follows.** Hit windows, cancels and movement live in the simulation. The clip reads that state and shows it. If they disagree, retime the clip. If the rule feels wrong, ask the designer with numbers. This is a studio rule.
2. **Contact pose and hit window share the same moment.** The first active tick shows the arm at full reach, and the pose holds until the window closes. Picture, trail and hit area also share the same reach. A mismatch reads as a cheat in one direction and lag in the other [1].
3. **Answer the press on the first frame.** Jump straight to a clear wind-up pose instead of easing out of idle. Small jabs may need no wind-up. Count frames from press to the first new silhouette [1][2].
4. **Pay for weight after the hit.** Put the impact early in the move and let recovery show the force. Notes on Sakurai's practice put contact about a quarter to a third of the way in, and earlier for quick moves. Treat that as a rule of thumb. When control returns, the character must look ready [1][3].
5. **An attack tell is a time budget.** Clear tell ≥ time to notice and decide + time for the answer to start. Count only time when the tell can be seen. One analyst of Dark Souls 3 argues that signal plus attack should last at least 340 ms, longer for new moves, and says the game sometimes goes below that [21]. Test your own players.
6. **Effects frame the pose and never replace it.** Leave gaps around the body, draw thick smoke behind, start at the action and fade quickly. A trail shows the true reach [4][9][23].
7. **Write time in milliseconds, then convert.** Clips may run at 24 frames a second, the screen at 60 and the rules at 120. Give each key moment in all of them. "Frame 8" alone means nothing [5].
8. **Match feet to ground.** Foot speed = ground covered in a loop ÷ loop time. It must equal movement speed. Change the playback rate or the stride before adding foot fixes. Past about 1.3 times (rule of thumb), make a new cycle instead. This is arithmetic, so check it every time.
9. **Strong keys, uneven holds.** Find the few poses that tell the story, test them as solid black shapes, and hold them for different lengths. Add in-betweens only where they help. Even spacing looks like floating [18][19][20][22].
10. **Freeze and shake the picture, never the hit area.** Hit stop scales with strength. The victim shakes more than the attacker, and the shake decays. Screen shake needs a few set patterns and restraint [4][8].
11. **Keep blends short, and cut into action.** Long cross-fades melt the first pose. Blend idles and walks. Snap into attacks and reactions [2][7].
12. **Make reactions unlike idle.** The first damage frame is extreme and lopsided. A small set by height and strength covers most needs [6].
13. **Test a rig at its limits before animating on it.** Bend elbows, knees, shoulders and hips fully. When sharing motion between bodies, match bone names and rest poses, and scale travel by hip height [13][16].
14. **Motion must survive any frame rate and any setting.** Drive it from elapsed time or simulation state, not from frames drawn [10][11]. Give reduced motion the same information with little movement [17].

## Workflow

1. **Get the numbers.** Output: a timing table with the rules in ms and ticks. Check: the designer owns and agrees every value.
2. **State the idea.** Output: one line, such as "heavy, spent, open to a counter". Check: it matches the move's job in play.
3. **Act it and gather reference.** Output: notes or thumbnails of three to five keys. Check: each reads as a silhouette at game size.
4. **Block in the game with held poses.** Output: a stepped clip on real timing, no in-betweens. Check: contact sits on the window and the move already plays well.
5. **Test feel before polish.** Output: notes from play at normal speed. Check: the designer and a player accept the timing.
6. **Refine.** Output: spacing, arcs, overlap and recovery. Check: contact and cancel moments have not moved.
7. **Add effects, sound markers, hit stop and shake.** Output: each on a named moment. Check: turn each off in turn, and keep only what helps.
8. **Check transitions.** Output: a list of every state it can enter or leave, including being interrupted and dying. Check: no pops, stuck effects or sliding feet.
9. **Hand off.** Output: clip, timing table before and after, calm version, cost and open questions. Check: QA can repeat each capture.

## Quality checks

- A new silhouette within 50 ms of the press for core actions. This is a studio target, not a law.
- Contact pose within one drawn frame of the first active tick. At 60 frames a second that is 16.67 ms.
- Trail and hit reach differ by no more than 5%, as a studio target.
- Clip length equals move length, and the pose reads as ready by the cancel moment.
- Clear tell time, minus hidden time, meets the written reaction budget.
- Foot speed within 2% of movement speed at a steady walk, as a studio target.
- Same duration at 30, 60 and 120 frames a second [10].
- No more than three flashes in any second over the size limit [17].
- Gameplay never depends on an animation event. Markers drive sound and effects. Skipping one must not skip a hit.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| "Late and floaty" | Contact pose after the hit window, long blend, soft first pose | Line up in ms, cut the blend, start on a strong pose |
| "Came out of nowhere" | Tell hidden, small or too like idle | Clear the effect off the body, enlarge the first pose |
| "Looks like ice" | Stride and speed disagree | Compute foot speed, then set the rate |
| No impact | Even holds, no recovery | Hold contact and lengthen the follow-through inside the move |
| Feet pop on hit | Root moves between clips | Compare root position on the first frame of each |
| Effect stuck on screen | Clip interrupted before its "off" marker | Stop effects when the state ends |
| Faster on some screens | Motion counted in drawn frames | Use elapsed time |
| Collapsing elbow | Poor weights or too few edge loops | Fix the weights in the bent pose, then the mesh |

## Where experts disagree

- **Response or weight.** Classic animation wants wind-up, and players want speed [18]. Give player moves an instant strong pose and heavy recovery. Give enemies long, readable wind-ups.
- **Root motion or in place.** Movement baked in the clip keeps feet planted. Movement in code stays responsive and easier to network. Use code for the player in fast games, and baked motion for big enemies or scenes when the simulation agrees.
- **Smooth or limited.** Fewer, stronger drawings read well at small size [19][22]. Realistic 3D exposes missing frames. Follow the style guide and keep it consistent.
- **More hit stop or less.** It sells force and interrupts flow [4]. Save long stops for rare, strong hits.

## Working as an agent

**With files and code alone:** build timing tables, retime clips, convert units, animate with code or sprite rows, compute reach, foot speed and tell time, and write tests that compare contact with the hit window.

**Needs outside tools:** a browser or engine to capture frames, a 3D package for rigs and weights, motion capture, a video viewer.

**Only a person can judge:** whether it feels heavy, funny or alive, whether the tell is fair to a new player, and whether shake is comfortable.

A correct table is not proof of good feel. Say plainly that nobody has watched it, if nobody has. Character looks belong to `characters`; rules belong to the designer.

## Study next

- What reaction times do our own players show, on touch and on keyboard?
- How small can a pose change be and still read at 32 pixels?
- When does hit stop start to feel like a dropped frame?
- What is the lightest way to test animation timing in every build?
