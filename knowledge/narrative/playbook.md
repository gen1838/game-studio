# Narrative playbook: story, dialogue and quests

## What good looks like

The player always has a reason to act and something they can do next. Choices are understood before they are made and answered after. The world remembers, and never contradicts what the player did. Words are few, each voice is distinct, and the story could not be moved to another game unchanged. Every path has been walked by a machine and the important ones read by a person.

## Principles

1. **Write for the action, then the words.** Decide what the player does, learns and feels in a scene before writing a line. A script that ignores level, animation and time costs others their work [17].
2. **Cut until it hurts, then cut once more.** Players came to play. Endless Sky's writers are told they are making a game, not a novel [4], and Bastion's narration had to be short to keep up with play [23]. Give one idea to a line, and put instructions in the fewest plain words.
3. **Let the shape do the branching.** Pure branching doubles content at each choice. Use branch and bottleneck: paths split, rejoin, and leave flags behind that change later scenes [13]. Ink's weave exists for the same reason: flow falls forward, so it is hard to break [1].
4. **Every flag needs a writer and a reader.** Keep a ledger: name, start value, where set, where read. Declare them all in one place, as inkle does [2]. A flag set and never read is a promise not kept. A flag read and never set is a dead line. Tools default unknown conditions to false or zero, so a typo fails in silence [6].
5. **Define a condition once.** Name the idea ("the smith trusts you") and reuse it, so one scene cannot disagree with another [8].
6. **Never leave the player with no move.** Every screen of choices needs one that is always open. In loops, once-only choices run out, so add a repeatable one or a fallback [1][4].
7. **Refusal is an outcome, not a failure.** Tell "not now" from "never", and make sure the wording says which [5]. CD Projekt's quest team prefers consequences to quest failure [17].
8. **Make consequences land and be seen.** Delayed results feel strongest, but only if the player can connect them to the choice. If they cannot, the work is wasted [17]. Plant a reminder.
9. **Characters want things without the player.** Let them refuse, leave and change their minds. The world should not exist to serve the hero [20].
10. **Do not put feelings in the player's mouth.** Avoid telling players what they feel or who they are, unless the game has a fixed hero [4].
11. **Pick lines by the most specific match, with a plain line underneath.** Valve's rule system chooses the rule matching the most facts and falls back to general ones [12]. Storylet systems do the same and avoid recent repeats [7][14].
12. **Test by machine, then by reading.** Random and exhaustive runs find stuck states; they cannot find dull ones [3][10][16].
13. **Prepare every line for change.** Stable line IDs tie text to voice, translation and timing. Note speaker, listener and situation. Never build sentences from pieces [8][21].

## Workflow

1. **Agree the promise.** Output: one paragraph on who, what they want, what stands in the way and what the player decides. Move on when the owner says yes.
2. **Map beats to play.** Output: a table of beat, player action, new information, change in state. Move on when no beat is only talk without a reason.
3. **Draw the structure.** Output: nodes, choices, bottlenecks, endings. Move on when each ending is wanted and its cost in words is known.
4. **Write the flag ledger.** Output: flags and items with writers and readers. Move on when none is an orphan.
5. **Rough in plain words.** Output: a playable version in ugly text. Move on when someone else can finish it and retell it.
6. **Check it by machine.** Output: results of the walk below. Move on at zero stuck states and zero unreachable nodes, or a written reason.
7. **Write for voice, then read aloud.** Output: final lines. Move on when lines are recognisable with names covered.
8. **Hand to others.** Output: scene file, IDs, speaker notes, state list, and what sound, art and levels must supply. Move on when each has confirmed.
9. **Read in the game.** Output: notes from a full play in context, on the smallest screen. Move on when text fits, timing works and hints agree with real rules.

## Quality checks

| Check | How to measure |
|---|---|
| Reachable | From the start, exploring every choice with real state, every node and ending is visited |
| No dead ends | Every reachable state that is not an ending has at least one open choice |
| Always finishable | From every reachable state, some ending can still be reached |
| No contradiction | For each dead, absent or informed character, list every line that assumes otherwise, and show it is gated |
| No orphans | Each flag has at least one set and one read |
| Honest choices | The choice text predicts the kind of result. No choice kills or closes a path without warning |
| Hints are true | Every instruction matches current rules and controls |
| Choice count | About three to five at once. Rule of thumb [18] |
| Lines | One idea each; fits the box at 200% text; at most 38 characters a subtitle line [22] |
| Coverage | Share of lines seen in random runs, with unseen lines explained [10] |

Checking the *pair* of node and state matters. A drawing of the graph can look connected while the flags make a node impossible. Method: `topics/state-and-testing.md`.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Player stuck in a conversation | Once-only choices used up, or all gated | Add an exit that is always open |
| Ending nobody sees | It needs two flags that exclude each other | List what sets each; change one gate |
| Quest cannot finish after a trade | A needed item can be given away | Refuse the trade, offer another way, or allow a second copy |
| Dead character speaks | A shared scene was not gated | Gate on the character's state, and write the other version |
| Reaction never appears | Misspelled flag | Check all names against the ledger by script |
| "My choice did nothing" | The result is hidden or unrelated in time | Mention the cause when the result arrives |
| Skipped dialogue | Too long, or repeats what was shown | Cut to the one new fact |

## Where experts disagree

- **Full branching, bottlenecks or storylets?** Branches are strongest for a few big moments. Bottlenecks suit a fixed plot. Storylets suit replay and open worlds [13][14]. Our judgement for a small team: bottlenecks first, storylets for chatter.
- **Show consequences, or let them surprise?** Our judgement: tagging every choice teaches players to play the tag, and hiding everything makes results look random. Warn about the stakes, not the result.
- **Write content few will see?** Josh Sawyer has argued for reacting to players though much goes unseen [19]. CD Projekt warns against spending on results the player cannot notice [17]. Spend on small lines that recognise an action before large secret scenes.
- **Automated testing or readers?** Failbetter used random runs to find stuck scripts in Mask of the Rose, and steered them to act more like a person [16]. They answer different questions, so do both.

## Working as an agent

**Alone, with files:** structure, ledger, dialogue data, walking every state by script, name checks, line counts, contradiction lists, first drafts.

**Needs others:** text fit and timing in the running game, voice, animation, translation.

**Only a person can judge:** whether a joke lands, a voice is alive, or a choice hurts. A machine that reaches every line says nothing about whether the line is worth reading. Never report "engaging". Report what was walked, how many states, and what no one has read yet.

**Guard your voice.** Drafts from a model drift to the same rhythm: tidy triples, stated feelings, everyone equally polite. Give each speaker a want, a habit and words they never use. Then cut the line that explains.

**This studio today:** One Dash has almost no story. Its words are instructions, results and menu text. Treat those as narrative too: short, true and in one voice. Do not add plot without the owner's approval.

## Study next

1. How few words can carry a story in a game that lasts under five minutes?
2. How do teams record why a choice matters, so later writers keep the promise?
3. Which random player behaviors find the most story errors?
4. How do small games get useful story feedback from five readers?
