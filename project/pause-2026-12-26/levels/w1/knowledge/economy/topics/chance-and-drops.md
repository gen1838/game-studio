# Chance, streaks and drops

Read this when anything is rolled: loot, rewards, critical hits, random events.

## Build the table

- **Use weights, not percentages** [25]. Chance = own weight / total. Adding an entry then never needs the others rewritten.
- **Make "nothing" a real entry** [25]. One number then sets how generous the table is. Raise "nothing" from 50 to 100 in a table of 100, and an entry of weight 10 falls from 10 to 6.7 percent.
- **Recalculate every shown chance after any change.** Adding one item lowers all the others.
- **Fix the total where it matters.** To pay exactly 100 coins a day, draw without replacement from 10 ones, 4 tens and a fifty [25]. The order is random and the sum is not.
- **Save the random state with the game**, so that reloading does not reroll the prize [25].

## Every streak will happen to someone

At 10 percent a try, with independent rolls:

| Tries with nothing | Share of players |
|---|---|
| 10 | 35% |
| 20 | 12% |
| 29 | 5% |
| 44 | 1% |

Shay Pierce's puzzle game dealt one colour nine times running in ordinary play [26]. Players read long streaks as cheating. Work out the 1 in 100 case before release, and decide whether you could defend it to that player.

## Three ways to limit streaks

| Method | How | Watch for |
|---|---|---|
| **Bag** | Fill with the exact mix, draw until empty, refill | Streaks can still cross a refill. One prize in a bag of 10 can leave 18 blanks between prizes. Careful players can count what is left |
| **Rising chance** | Raise the weight after each miss, reset on a win | The true average is higher than the starting chance |
| **Late help** | Leave the roll alone until two or three times the expected wait, then raise the chance | Barely changes the average; most players never see it |

Diablo III used the third kind for legendary items [26]. It is the gentlest first choice.

## A guarantee changes the odds

This is the usual mistake. One published example starts at 10 percent and guarantees the drop after five misses, by shrinking the other weights each time [25]. The chances by roll become 10, 12, 16, 22, 36 and 100 percent. The true rate is **one in 4.2, or 24 percent**, not 10 (our calculation).

For a flat chance with a hard guarantee:

| Shown chance | Guaranteed on try | True rate |
|---|---|---|
| 10% | 10 | 15.4% |
| 10% | 20 | 11.4% |
| 1% | 100 | 1.6% |

To keep a true 10 percent with a guarantee on try 20, start at 8.2 percent. On try 15, start at 6.1.

Formula: average tries = the sum, over each try, of the chance of getting that far. True rate = 1 / average tries.

Always give the model the **true** rate. If odds are shown to players, show both the starting chance and the guarantee. If real money is involved, stop: that is an owner decision (playbook, principle 13).

## Before you hand over

- Table with weights, chances and total.
- True rate after any streak rule, with working.
- Longest dry run for 1 player in 100.
- What happens on reload, and when the bag refills.

Numbers in brackets refer to `../references.md`.
