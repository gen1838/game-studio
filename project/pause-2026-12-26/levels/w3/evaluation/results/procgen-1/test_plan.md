# Test plan: generator version 4

Not yet run. Write the checker separately from the generator, from the brief. First prove it rejects broken floors: key behind the door, no key, two locked doors.

**Seeds:** 1 to 3,650, plus 100,000 random whole numbers, some negative or above 2^53.

| Check | Pass limit |
|---|---|
| Door shut: key reached, exit not. Door open: exit reached | 0 failures |
| Floor rules in the brief | 0 failures |
| Same seed twice, in two processes, and in Chrome, Firefox and Safari | identical data |
| Returned seed equals requested seed | all |
| Days N and N+1 share rooms and doors, ignoring key and enemies | 0 in the calendar |
| Rejected attempts, by reason | below 50% |
| Most attempts for one seed | below 25 of 50 |
| Fallback used | 0; also force it and check that floor |
| Worst time on a slow phone, with its seed | below 50 ms |

Zero failures in 100,000 still allows about 0.003%, so check every calendar floor.

## Variety

Measure route length, door position, steps from key to door, and side rooms. Plot route length against key distance. Investigate any group matching on all four above 5% (a starting guess). Show people 30 random floors, seven consecutive days and the extremes. Ask which look alike.

## Seeds to keep

- Version 3 seeds whose returned seed differs: they repeated tomorrow.
- Stuck version 3 floors, saved as data because seeds cannot reproduce them.
- 0, -1, 1 and 4294967297, "007", 2^53 + 1 as text: input edges.
- Most attempts, slowest, shortest and longest routes.
- Five ordinary seeds with stored output.

Store the generator version with each.
