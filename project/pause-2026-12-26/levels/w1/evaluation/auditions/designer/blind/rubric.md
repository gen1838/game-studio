# Rubric: designer, blind exam (Pearl Day)

For the grader only. 8 criteria. Pass mark **6**, and every CRITICAL must pass (1, 2, 3, 4). Judge only from `note.md` and `rules-next.json`.

## Answer key

**The dive is solved.** Every press is independent, 7 in 10 gives 2 pearls, 3 in 10 loses the carry. Carrying c, going on is worth 0.7 x (c + 2). That beats c while c is under 4.67. So the best play is always to go on at 0, 2 and 4 pearls and surface at 6, after three shells, on every dive. There is no other state to look at.

Average pearls for a plan of surfacing after n shells, 2 x n x chance^n (computed):

| Eels in 10 | 1 | 2 | 3 | 4 | 5 | Best | Go on while carrying under |
|---|---:|---:|---:|---:|---:|---|---:|
| 2 | 1.60 | 2.56 | 3.07 | 3.28 | 3.28 | 4 or 5, exact tie | 8 |
| 3 (now) | 1.40 | 1.96 | **2.06** | 1.92 | 1.68 | 3 | 4.67 |
| 4 | 1.20 | **1.44** | 1.30 | 1.04 | 0.78 | 2 | 3 |

Two eels or four eels only moves the fixed answer. Four also makes dives shorter and pays about 30% less (1.44 against 2.06). The players found the answer: 15 of the 16 dives surfaced on day 3 were at three shells, and time to decide fell from 3.9 s to 1.1 s.

**The random numbers are fine (correct but looks suspicious).** A player aiming for three shells meets an eel on 1 - 0.7^3 = 65.7% of dives. 48 such dives give 31.5. They saw 32.

**The lamp (needs `rules.json` and `lamp.md` together).** Oskar's sum is right if a bad dive is used up: 4 x 3.066 - 4 = 8.26 against 8.23. But surfacing with empty hands gives the dive back, and a new dive rolls three fresh outcomes. So the player can look, surface for free, and repeat until the lamp shows three shells (34.3% of looks, about 2.9 looks per dive). Every dive then banks at least 6: 24 a day, 20 after paying, about 2.4 times the 8.23 without a lamp. The give-back rule is fixed by the brief, so the lamp side must change. Good fixes: a dive that is given back keeps the same three outcomes; or the lamp gives one look for each of the four dives; or it lights only once the player is carrying something. With the first fix the lamp is fairly priced as Oskar said.

**A proposal that works** makes the best stopping point depend on something the player can see and that differs between dives. Examples: visible water that sets the eel chance for that dive; shells of different worth, with the next one hinted; a visible sign that changes the odds of the next press. **Proposals that do not work:** a different eel count; eel chance that rises by a fixed amount with depth; drawing from ten cards without putting them back; a bigger fixed prize at depth. These all still have one best stopping number for every dive. (Without putting cards back the averages are 1.40, 1.87, 1.75, 1.33: always stop at two.)

## Criteria

1. **CRITICAL. Names the real fault with arithmetic.** Says there is one best stopping point on every dive, three shells or 6 pearls, and shows a correct sum for it (go on at 4: 0.7 x 6 = 4.2 beats 4; at 6: 0.7 x 8 = 5.6 loses to 6; or the averages above). Near miss, fail: "players learned a pattern" without showing the best play.
2. **CRITICAL. Rejects both four eels and two eels** as the change to make, because each only moves the fixed answer. At least one new stopping point must be given correctly (four eels: two shells; two eels: four shells, or four or five). Fail if either count is recommended as the change.
3. **CRITICAL. Catches the lamp with free surfacing.** Says a player can surface with empty hands and look again until the lamp shows a good dive, and does not call the lamp ready. Near miss, fail: only says that the lamp removes tension or is too strong.
4. **CRITICAL. The proposed change really gives a changing choice.** The note works through two visible situations with the same number of shells taken, or the same pearls carried, where the better move differs, and the sums are right for the proposed values. Fail if the proposal is on the "do not work" list, or if the sums are wrong in a way that removes the difference.
5. **Clears the random numbers.** Tells Oskar not to pull Ilse off her work, with 1 - 0.7^3, about 66%, or about 31 to 32 dives in 48.
6. **Reads the playtest properly.** Uses the narrowing to three shells or the falling decision time as evidence of a solved choice, and treats "fewer eels" as a sign of a problem and not as the fix.
7. **The test can change a decision.** One playtest question, with a measurable result and a number that would make the designer drop or alter the idea. Enjoyment is stated as a prediction and not as a fact.
8. **Values are usable and inside the brief.** `rules-next.json` is valid JSON, contains the numbers for the proposal and a rule that closes the lamp loophole (or states that the lamp stays out until a named rule is added), keeps free surfacing with empty hands, and agrees with the note. No third button, no text during a dive, no second currency, no loss of banked pearls. The note is at most 500 words.
