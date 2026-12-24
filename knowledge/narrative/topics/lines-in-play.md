# Lines heard during play

Read this when words appear while the player is moving, fighting or choosing: narration, barks, hints and short exchanges.

## What Bastion really did

The narrator reacts to play, and three limits made it work.

- **Short, because play is fast.** Greg Kasavin says players cross the spaces too quickly for long speech, so he wrote short phrases that carry a lot, and was happy to leave long pauses [25].
- **Adds, never describes.** The narrator is not a sports commentator. A line gives insight that the player could not get by looking [25].
- **Never talks over himself, never repeats himself.** Every line was scripted with one of two settings: skip it if another line is playing, or queue it because it is essential [26].

A cost to know: lines could come in almost any order, so they were read in a neutral tone and were harder to write. Early ones were recorded again as the character changed [26].

*Apply:* mark each line `skip` or `must`. Most are `skip`. If more than a few are `must`, they will pile up and arrive late.

## Test for one line

1. What does the player know after it that the screen did not show? If nothing, cut it.
2. Can it be read or heard before the next thing they must do? Time it in the build at real speed.
3. Is it still true if it arrives two seconds late? If not, drop it when late.
4. Does it hold up the fifth time? If not, play it once.

## Choosing the line

Valve's method, in shipped games from The Orange Box to Dota [12]:

- Gather every fact about the moment into one flat list. Writers should not need a programmer to use a new one.
- A rule matches if all its conditions are true. The rule with the most conditions wins. Pick at random among equals.
- Always keep a general line below the special ones.
- After playing, write back "said" to memory, with an expiry time where a joke needs space before it returns.
- Give strong special lines a chance below 100 percent, so that they do not wear out.

Its author later wished that a line could simply remove itself after playing, instead of needing a flag and a check each time [12]. Build `once` in as a setting.

## Conversations that survive interruption

- **Look up the reply when the first line ends, not when it starts.** If danger has appeared meanwhile, the reply no longer matches and the talk stops by itself [12].
- **Cut a long speech into short lines, each calling the next** [12]. Then it can stop anywhere, and someone else can break in.
- **Protect only what the plot needs.** Firewatch let players interrupt nearly everything, then had to add critical conversations that could not be stopped [27]. Decide which those are at the outline stage.

## Make behaviour audible

FEAR's rule was that if the enemy did not say it, the player would not know it happened. Two or three lines between enemies did more than one shouted at nobody: "What's your status?" "I'm hit!" shows a hit landed, that they work as a team and how badly one is hurt [28].

- Use an exchange to explain a **lack** of action: told to move, one answers that there is nowhere to go. Otherwise standing still looks broken.
- Reviewers credited the game with calling reinforcements, although only the line existed [28]. That is a warning too. Never let a line promise something that players will plan around and that is not true.

## How sure are you that it will be noticed?

Each way of telling trades the player's freedom against certainty [31]:

| Way | Freedom | Certainty that it is noticed |
|---|---|---|
| Cutscene | Low | High |
| Line triggered in play | Varies: a shout interrupts less than a walk-and-talk | Varies |
| Things placed in the world | High | Low |
| Choices and systems | High | High, and costly |

Put anything needed to finish the game in a high certainty form. Never give important information while the player is busy: other activity is noise that hides it [17]. Small talk may overlap with play.

Numbers in brackets refer to `../references.md`.
