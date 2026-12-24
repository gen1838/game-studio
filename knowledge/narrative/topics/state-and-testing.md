# State ledgers and walking the story

Read this when a story has flags, items, loops or more than one ending. Deciding how many branches to have comes first: `choices-on-a-budget.md`. Reference numbers are those in `references.md`.

## The ledger

One table, kept beside the story data:

| Name | Type and start | Set by | Read by | Means |
|---|---|---|---|---|
| `mara_trusts` | false | `mill:help` true, `mill:accuse` false | `gate`, `ending_shared` | Mara will speak for you |

Rules:

- Start values are written, never assumed. Engines give an unknown flag false or zero [6].
- Name the fact, not the scene: `bridge_is_down`, not `scene_4_done`.
- Prefer one state with several values to several flags that must not be true together. `tam = alive, hurt, dead` cannot contradict itself. Two flags can.
- Name a shared condition once [8]. If three scenes ask "can the player cross?", they ask the same function.
- Sort facts into three kinds, because each goes wrong differently [9]: **world** (what is open, held, present), **knowledge** (what the player has learned) and **recent past** (what just happened). Most repeated or tone-deaf lines are a missing "recent past" check.
- Give each fact a scope: this object, this scene, this day or the whole game [27]. A fact with a small scope cannot leak into a later chapter.
- Track little for the whole game. 80 Days kept a handful of stats and traits from city to city and let everything else stay inside its episode, so scenes could be written in any order [29].
- A flag may go back to false. List those first, because they are how two needed flags come to exclude each other.

## Walking every state

A node is not a position. The position is **node + flags + items + used choices**. Check that.

```
start = (first node, start flags, items, no choices used)
queue = [start]
while queue:
    s = queue.pop()
    choices = those open in s
    if none and node is not an ending: report STUCK with the path
    for c in choices:
        t = apply(c, s)
        if t is new: remember parent and add to queue
```

Then ask four questions of the full set of states:

1. Which nodes and choices never appeared? These are unreachable.
2. Which states are stuck?
3. From which states can no ending be reached? Walk backwards from the endings. This finds loops that never end, where the player still has choices but none of them help.
4. Which states break a rule you wrote down, such as "Tam is dead and a line by Tam is shown"?

Question 3 matters most in hubs. A player who can go round for ever is as stuck as one with no choices, and question 2 will not see it.

Report the **shortest path** to each failure as the list of choices to press. Anyone can then repeat it.

If numbers or many flags make too many states, cap the numbers, walk one chapter from each possible starting state, and add random runs. ChoiceScript does both kinds: one tool forces every line, the other plays at random with a seed [3][10]. Print the seed, so that a failure can be repeated.

Random runs are a poor copy of a person, and they check neither meaning nor what is really in the 3D world [9]. Use them to find stuck states, never to judge a story.

**Save the choices, not only the state.** 80 Days shipped after seven or eight friends had tested it, and players were soon stuck in two places. The team could find the faults only because each report carried a save with every choice made so far [29]. Put that list in our bug reports from the first build.

**Test leaving halfway.** Firewatch lets players interrupt. Its worst faults came from conversations cut off before their last line, which left a fact wrong or controls switched off [27]. For every scene that sets something at the end, stop it after each line and ask what is now false. Better: let the scene own its state, and clear it however the scene ends.

## Doing it without a script

In a small file, do this by hand:

1. For each ending, write its conditions. For each condition, write who sets it, and who *clears* it.
2. Look for a pair where setting one clears the other, or where the place that sets one can only be entered after losing the other.
3. For each item, write who takes it away. Then search for places after that which need it.
4. For each hub, cross out every once-only choice. What is left? Is any of it open when all items are gone?
5. For each death or departure, search the whole file for that name.

## Repairs, cheapest first

| Problem | Repairs |
|---|---|
| Impossible ending | Loosen one gate; let the clearing action be repaired later; or remove the ending and say so |
| Lost item | Block the trade with a reason; give a second way through; make the trade itself the way through |
| Empty hub | Add a repeatable exit. Its words should fit someone who has tried everything |
| Contradiction | Gate the line, then write the line for the other state. An empty space also feels like a bug |

Do not fix a contradiction by deleting the choice that caused it. The choice was the point. Keep the player's intent, and repair what follows.

After a repair, walk everything again. A loosened gate often opens a second hole.

## Coverage is not quality

A clean walk proves that the story can be finished, not that it is worth finishing. It also visits states no person would choose, so rank problems by how a real player would meet them: likely paths first, then strange ones. State the walk as numbers ("212 states, 0 stuck, 4 of 4 endings"), and say separately who has read it.

## Storylets and barks

When content is picked by conditions rather than drawn as a graph:

- Keep one line with no conditions for each situation, so there is always something to say.
- Choose the most specific match, then the least recently used [7][12]. Counting conditions was the best score Valve found [12]. How the line then behaves in play: `lines-in-play.md`.
- Test with sample worlds: write 10 to 20 typical states, and record which line each one picks. Changes in that list show what a new line has stolen.
- Track lines that never win. They are unreachable content, although nothing is broken.
