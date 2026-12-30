# Flight 11, "clumsy refuses": decision of the designer, 30 December
Full text: project/kitewake/design/second-turns.md, "After the series of 30 December". Start after the lead has told the owner.
1. npc, `fergus.gd`: when he goes to hide (`_gain`), take the nearest cloud whose middle is at least 250 m from the player; if none, the nearest, as now. The number goes into `habits.json`. `_leave` stays as it is.
2. levels, series: per hiding print the player's distance to the bell at its start, whether the bell had rung, and whether the trap sprang.
3. levels, series: find out why refusing fights 9, 11 and 18 speak "130" (he goes home from the trap) but count 0 strikes. Fix the counter, not the limit.
4. Limits: all six unchanged. New: median hull lost, clumsy refuses at least 30 below clumsy goes (now 30 against 60).
5. Fly again on the PC: clumsy goes, beginner goes, clumsy refuses, 20 each.
6. One attempt. A miss goes to the owner; nothing more is tuned.
