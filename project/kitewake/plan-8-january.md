# Plan to 8 January 2027 (D48)

Replaces the dates in `ten-days.md`. Its rules, above all the quality rule (D32), stay.

| Until | What exists | Who |
|---|---|---|
| 31 Dec | New look in the real game on all islands. Loads, flights 8, 9, 10, 10b, 16, 18. Solid shapes of Long Breath and Halfloaf. Shrug finished | art, gameplay, levels A, environment A and B |
| 2 Jan | Flights 11 to 17, 18b, 19, 20. Maud, the twelve and the shared load tried. Sunday, Ladle | levels A and B, npc, gameplay, environment A |
| 3 Jan | **Checkpoint:** the lead tells the owner whether the date holds, and if not, what the choice is | lead |
| 5 Jan | All flights playable from start to end. All islands and people in the new look | all |
| 6 to 7 Jan | QA of the whole story, owner and friends play, repairs. No new features | qa, all |
| 8 Jan | The full story in the owner's hands | lead |

## Who has what

- **Levels A:** 8, 16, 18, 9, 10, 10b, 11, 13, 14, 15, 21, 23. Owns `runner.gd`, `facts.gd`, `map.json`, `story/lines.json` and the pieces; levels B sends changes to them as small patches.
- **Levels B:** 12, 17, 18b, 19, 20, 22, 22b, 24, 25, 26, 27, 28. Owns their flight files and tests.
- **Environment A:** Doorstep, Crack, decks, small rocks, Shrug, Sunday, Ladle, Mind the Goat, counts. Owns the island maker, `pieces.json` and `sky/light.gd`; environment B sends changes to them as small patches.
- **Environment B:** Long Breath, Halfloaf with the bell tower's place, the cloud that comes down.

## Risks

- **The weekly usage limit.** Last week nearly all of it was used in about two days. If it stops the work, nothing moves until it resets on 5 January at 04:00 UTC. So: short reports, few pictures, no work beyond the plan.
- Flights 21, 26 and 27, Long Breath and Halfloaf: parts of them were never tried.
- If time runs short, the lead goes to the owner with a choice. Nobody lowers quality or cuts something on their own.
