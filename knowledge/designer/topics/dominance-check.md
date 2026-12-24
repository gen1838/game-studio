# Checking for a dominant option

Read this before adding, changing or approving abilities, weapons, upgrades or routes that compete with each other.

## Terms

- **Dominant option:** at least as good as every alternative in every situation, and better in some. Game theory calls the best reply to one situation a best response; a dominant option is the best response to all of them [11].
- **Dominated option:** something else is always at least as good. Nobody informed should pick it.
- **False tradeoff:** a listed weakness that never costs anything in the situations the game contains.

Players find dominant options quickly and keep using them, even when it makes the game dull for them [15].

## Method

1. **List the real situations.** Take them from the levels and encounters that exist, not from imagination. Include distance, number of targets, time, resources left and player skill.
2. **Pick one measure that matters.** Damage in the fight, time to clear, health left or coins per minute. If two measures matter, make two tables.
3. **Apply the limits.** An option is held back by whichever runs out first:

   `uses = min(cooldown limit, uses the resource allows)`

   `result = uses x targets really hit x effect per target`

   Remember starting resource, regeneration, refunds, wind-up, overkill and misses. A refund changes the net cost, but the full cost usually has to be in hand first. Step through the uses one at a time when unsure.
4. **Fill in the whole table.** One row per option, one column per situation. Mark the best in each column.
5. **Read it.** One option marked in every column is dominant. An option never marked is dominated or needs another reason to exist, such as being easy to use.
6. **Test each claimed weakness.** Find a column where it changes the result. If there is none, it is a false tradeoff.
7. **Test simple combinations** if the player may mix options. Two ordinary options can form one dominant pair.

A table is a model. It says nothing about feel, difficulty or fear, and players may not be able to perform the best line. It tells you where to look.

## Choosing a fix, best first

1. **Give the situation a say.** Limits on targets, range, timing or conditions change the *shape* of an option's results. These separate options most cleanly.
2. **Make the cost real.** If the option never runs out of its resource, removing a discount may change nothing. Find out what truly limits it first.
3. **Raise the neglected option** where it should win.
4. **Scale damage or price** last. If two options grow in the same proportion, scaling one only swaps which is dominant.

Change the fewest numbers, keep the option's identity and rebuild the whole table afterwards. Autobalancing research starts the same way: decide how options should fare against each other, then search for values that produce it [23].

## Worked example

Two traps for a tower game. Waves have 1, 4 or 8 enemies. The player has 60 gold per wave.

| | Cost | Hits | Damage each | Most per wave |
|---|---|---|---|---|
| Spike | 20 | 1 | 50 | 5 |
| Net | 15 | up to 4 | 20 | 4 |

Uses: Spike min(5, 60/20) = 3. Net min(4, 60/15) = 4.

| | 1 enemy | 4 enemies | 8 enemies |
|---|---|---|---|
| Spike | 150 | 150 | 150 |
| Net | 80 | 320 | 320 |

Neither is dominant: Spike wins against one enemy and Net against groups. Now suppose Net's damage were 40. It would score 160, 640 and 640 and win every column. Cutting its damage back would work here because Spike's results do not grow with the crowd. If both hit groups, a damage cut alone could not separate them; a target limit could.

## Evidence from play

Use the table to form a prediction, then check behaviour:

- **Choice over time.** A shift towards one option as players gain experience is a stronger signal than overall popularity.
- **Use and success together.** Riot reads win rate alongside ban rate [19]; Slay the Spire's team compared how often a card was taken with how often it was in winning decks [18].
- **What people say.** Large visible numbers attract complaints. Efficient, quiet options do not. If comments and counts disagree, compute both and ask players why they switched.

Smogon's competition rules show a useful discipline for borderline cases: "it is popular" is a weaker argument than "it takes away the effect of skill" [25].

## What to hand over

The table with working, the option at fault, the property that causes it, the smallest change, the new table, what the player now weighs up, and one playtest question with a result that would reverse the decision.

Numbers in brackets refer to `../references.md`.
