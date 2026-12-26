# Playbook: gameplay engineer

Source numbers refer to `references.md`.

## 1. What good looks like

The player presses, and the game does what they meant, every time, on every machine. Rules live in one place and match the approved numbers. Every input has one clear outcome with feedback. Pausing, losing focus, failing and restarting never leave anything half done. The designer can change the feel by editing values, not code.

## 2. Principles

1. **The approved rules are the contract.** Read values from the rules file, never copy them into code. If a rule feels wrong or someone asks for something else, build the approved version and raise the question with its owner. Studio rule.
2. **Run gameplay in fixed steps.** Variable steps change jump height, collisions and feel. Count time in ticks, clamp long frames, limit catch-up. The drawn frame supplies time; the simulation uses it up. [1, 3]
3. **Turn raw input into intent, then use it once.** A drawn frame may hold no step or several. Latch a press until a step takes it, then clear it. Track whether the key is down separately, and ignore repeats: browsers send `keydown` again while a key is held. [2, 11]
4. **Be generous where intent is clear.** Short grace after leaving a ledge, a brief memory of an early press and small corner nudges make a game feel fair, and some of that help is hard for players to see. Every window is a design value with an owner. See `topics/timing-and-input-forgiveness.md`. [2, 13]
5. **Keep every timer inside the simulation, in ticks.** Wall-clock timers and animation callbacks run on through a pause. Freeze the simulation and everything freezes. [1, 10]
6. **Make states explicit.** Replace piles of true or false flags with one named state, plus entry and exit actions. Use a second machine for independent things such as a weapon. Keep tightly linked movement logic together in reading order. [2, 4]
7. **Accept first, celebrate second.** Publish an event when the rule accepts the action; art, sound and interface react to it. A refused press may give a quiet "not yet", never the success effect. Collect events after every step, not once per frame. [5]
8. **Restart by building a new state.** Resetting fields one by one always misses one. Make one function that creates the starting state, and use it for first start and restart. The physical key is not part of the run: remember if it is still held.
9. **Design interruption, not just action.** For each action, write what happens on pause, lost focus, death, a cutscene, a lost gamepad and the opposite input. Notice key releases even while paused.
10. **Collide so fast things cannot pass through.** Compare the largest move per tick with the thinnest collider. If the move is larger, sweep, split the step or thicken the wall. [7, 8, 19]
11. **Tune from what the designer can see.** Ask for jump height and time to the top, then derive: gravity = 2h / t², launch speed = 2h / t. Check the result in the real step, because common integration falls short. [15]
12. **Smooth the picture, not the rules.** Draw between the last two states so movement looks even at any refresh rate. Reset the previous state after a teleport or restart, or the player streaks across the screen. [1, 6]
13. **Test rules by machine, feel by hand.** Machines check limits, sequences and frame rates. Only play tells you if it is good. [2, 17]

## 3. Workflow

1. **Read the ticket, rules and contract.** Output: a table of rule, value, unit and where it is read. Move on when no needed value is missing.
2. **List the states and interruptions.** Output: states, transitions, and one line for each interruption. Move on when every pair has an answer.
3. **Fix the order inside a tick.** For example: timers, input, state change, move, collide, events. Output: that order in a comment. Off-by-one arguments end here.
4. **Build the plain version with shapes.** Output: one action, playable from input to event. Move on when it matches every number.
5. **Drive it without a screen.** Output: scripted inputs with expected ticks, positions and events.
6. **Break it.** Vary frame rate, hold, mash, pause mid-action, lose focus, fail, restart mid-action. Output: a result for each. Move on when none surprises you.
7. **Connect feedback through events.** Output: each event with its listeners. Remove all listeners once: the game must still play.
8. **Play and tune with the designer.** Change one value at a time and record before and after. Output: values approved in the rules file.
9. **Hand to QA.** Output: revision, exact steps, results, what was not run, known oddities.

## 4. Quality checks

- The same scripted input at 30, 60, 144 and 240 frames a second gives the same event ticks and end position.
- 100 separate presses give 100 outcomes: accepted or refused, none lost, none doubled. Include a press and release between two frames.
- Holding for two seconds gives one action unless the rules allow repeats.
- Each boundary is tested on the last allowed tick and the first refused one.
- A pause of ten seconds in the middle of an action changes no position, timer or event.
- Restart from every state equals a fresh start, compared field by field.
- Largest move per tick is below the thinnest collider, or sweeping is on. At 60 ticks a second, 240 units a second is 4 units a tick.
- No gameplay value is written in code as well as in the rules file.
- One very long frame does not teleport the player or let time run away. [1, 9]

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Presses vanish on fast screens | Input read and cleared per frame, and some frames have no step | Latch until a step takes it |
| One press acts twice on slow screens | The same press offered to every catch-up step | Clear it when used |
| Action repeats while held | Browser key repeat taken as new presses | Track key down and up |
| First press after a pause is ignored | Release was missed while paused | Keep listening for releases |
| Jump height differs between machines | Variable step | Fixed step |
| Sound plays but nothing happened | Feedback tied to the key, not the accepted action | React to the event |
| Player acts instantly after restart | Old press or timer survived | Build a new state |
| Movement stutters at 144 Hz | Drawing raw steps | Draw between two states |

## 6. Where experts disagree

- **Remember early presses?** Many platformers do, and it feels responsive. In games of commitment or tight resources it can act after the player changed their mind. Ask the designer; never add it quietly. [2, 13]
- **Physics engine or own movement?** Box2D's author says that character movement is specific to each game, and Celeste moved its characters with its own simple code. Use engine bodies for things that tumble, and your own movement for a character that must obey. [2, 5, 14]
- **Smoothing adds up to one tick of delay.** Usually worth it. For fast action, raise the tick rate first: one tick is 16.7 ms at 60 and 8.3 ms at 120. [6, 18]
- **One long file or many parts?** Celeste kept the player's main logic together on purpose. Split what other objects reuse, and keep order-sensitive logic together. [2, 4]

## 7. Working as an agent

**With files and code alone:** implement rules, write scripted input tests, compare frame rates in simulated time, find duplicated values, trace every interruption.

**Needs outside tools:** real input delay, real gamepads and touch, display rates, dropped frames, sound timing. Mark NOT_RUN and give the tester exact steps.

**Only a person can judge:** whether it feels good, whether a window is generous or sloppy, whether a miss felt fair. Never write "feels great". Write "matches the rules; feel not judged".

**In browser games:** drive drawing from `requestAnimationFrame`, whose rate follows the display and which stops in background tabs. Clear held input on `blur` and pause on `visibilitychange`; they are different events. Read gamepads every frame, since they are polled. [9, 10, 12]

**Engine notes:** Unity and Godot can read input in the drawn frame and act in the fixed step, so the latch rule applies there too.

## 8. Study next

- How do shipped action games measure delay from press to picture, and what do they accept?
- Which grace windows suit touch screens?
- How do teams keep feel stable when the tick rate changes late?
- What makes hit pause and camera movement help some players and tire others?
