# Measuring from press to picture

Read this when someone says the game feels slow, heavy or "laggy", or before you claim it is responsive. Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. Why not trust the code

The Call of Duty team's profiling tools said all was well while players complained. A camera pointed at the screens showed where the time went, and part of it was in an animation, not in the code being profiled [21]. A camera sees what the player sees.

An agent cannot do this alone. Prepare the build and the instructions, mark the result NOT_RUN, and ask a person with a phone.

## 2. What to expect

West filmed console games in 2008 and counted sixtieths of a second, with the television's own delay taken off [20]:

| Game or screen | Delay |
|---|---|
| Best case at 60 frames a second | 3, or 50 ms |
| Several fast action games at 60 | 4, or 67 ms |
| Best case at 30 | 6, or 100 ms |
| Grand Theft Auto IV at 30 | 10, or 167 ms |
| Heavenly Sword: attack, turn | 7 and 18 |

Old hardware, so not a target for a browser. Two lessons last:

- **Compare actions inside one game.** If an attack starts in 7 and a turn in 18, the turn has a bug. The engine has shown what it can do.
- **30 frames a second is not an excuse.** One 30 frame game answered in 6 while others needed 10 or more.

Studio starting limits for a browser action game on a desktop: 100 ms or less for the main action, no action more than 2 drawn frames slower than the fastest. Revise them after the first real measurement.

## 3. Prepare the build

1. A test page, or a debug switch, that turns the whole screen from black to white on the drawn frame after a press. This is the **floor**: input, browser and screen with no game.
2. The real action, with a corner square that flips on the simulation tick that accepts the press.
3. The tick number on screen in large, high contrast figures.

The three times split the delay: floor, wait for the tick, and time until the character visibly moves.

## 4. Film it

1. Film the button and the screen together, at 240 frames a second if the phone can. One video frame is then 4.2 ms.
2. Hit the button fast from above, so that the first fully pressed frame is clear [20].
3. Count from that frame to the first visible change in the **middle** of the screen. Screens refresh from top to bottom, so the place matters [21].
4. Do 20 presses for a first look; Goyette did about 50. Report average, lowest, highest and spread [21].
5. Write down build, device, browser, screen and its refresh rate, wired or wireless controls, and video rate [21].
6. Compare only runs made with the same equipment. Differences are reliable; absolute numbers less so [21].

Change one thing, measure again. When a camera run and an automatic test agree, use the automatic one daily and the camera when something feels wrong [21].

## 5. Where the time hides

| Finding | Likely cause | First fix |
|---|---|---|
| Floor is already high | Screen in film mode, wireless device, other tabs | Fix the set-up before the game |
| Floor good, square late | Press waits for the next tick, or is read after the step | Read input just before the step; raise the tick rate |
| Square on time, character late | Slow first animation frames, easing in | Start with a strong pose on the first frame |
| One action slower than the rest | It waits for another animation to end | Let input interrupt it [24] |
| Good on average, some very late | Long frames | Find the long task |
| Numbers good, still feels weak | No sound or movement feedback | Add placeholders first |

The last line is common. Pignole changed values and code without success; adding a jump sound, then a run animation tied to speed, made the same numbers feel quicker [24]. So add rough feedback **before** tuning movement values.

## 6. Report

State the floor, each action's average and worst, the number of presses and the equipment. Write "93 ms average over 20 presses on this set-up", never "responsive". Whether it feels good is still a person's judgement.
