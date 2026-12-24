# Procedural generation references

The research tools could open code and documentation on GitHub. Several key papers, books and blogs could not be opened and are `PARTIAL` from search excerpts. Long files of which only the relevant parts were read are also marked `PARTIAL`, with the part named.

1. Maxim Gumin, **WaveFunctionCollapse README**, 2016. https://github.com/mxgmn/WaveFunctionCollapse `READ` What the method promises (local likeness) and what it does not (success, structure).
2. Boris the Brave, **DeBroglie documentation, constraints**. https://github.com/BorisTheBrave/DeBroglie/tree/master/docs/articles `READ` Path, loop and border rules on top of tile constraints, and their cost.
3. Tom Coxon, **Metazelda README**. https://github.com/tcoxon/metazelda `READ` Lock and key dungeons that are solvable by construction, retry limits, an intensity curve.
4. Brian Walker and contributors, **Brogue CE `Architect.c`**. https://github.com/tmewett/BrogueCE/blob/master/src/brogue/Architect.c `PARTIAL` (level pipeline, loops, lakes, puzzle areas) A shipped pipeline: rooms, loops, lakes with checks, puzzle areas with rollback.
5. Brogue CE, **`Math.c` and change log**. https://github.com/tmewett/BrogueCE `READ` (`Math.c`; the change log was searched only) Separate random streams, fair shuffles, seeds that change between versions.
6. Dungeon Crawl Stone Soup team, **Level making introduction and advanced notes**. https://github.com/crawl/crawl/tree/master/crawl-ref/docs/develop/levels `READ` Hand made rooms in generated floors, map statistics, vetoes and retries.
7. Herbert Wolverson, **Rust Roguelike Tutorial, chapters 24 and 27**. https://github.com/amethyst/rustrogueliketutorial `PARTIAL` (main steps) Showing each step, removing unreachable areas, placing the exit far from the start.
8. Ahmed Khalifa and others, **PCG Benchmark README**. https://github.com/amidos2006/pcg_benchmark `READ` Scoring a batch on quality, diversity and controllability.
9. MDN, **Math.random()**. https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Math/random `READ` The seed cannot be chosen or reset.
10. bryc, **PRNGs for JavaScript**. https://github.com/bryc/code/blob/master/jshash/PRNGs.md `PARTIAL` (comparison, recommendations, seeding) Compared generators with code, and why to hash seeds. A hobby reference, checked against no paper.
11. MDN, **PerformanceLongTaskTiming**. https://developer.mozilla.org/en-US/docs/Web/API/PerformanceLongTaskTiming `READ` The 50 ms browser definition.
12. Nicolas Dubien, **fast-check README**. https://github.com/dubzzz/fast-check `READ` Property tests that report the seed and shrink a failure to a small case.
13. Godot, **Random number generation**. https://docs.godotengine.org/en/stable/tutorials/math/random_number_generation.html `READ` Separate generators and shuffle bags.
14. Maxim Gumin, **MarkovJunior README**. https://github.com/mxgmn/MarkovJunior `PARTIAL` (first part) Ordered rewrite rules with constraints on the future result.
15. PCGRL authors, **PCGRL README**. https://github.com/amidos2006/gym-pcgrl `PARTIAL` (first part) Learned generators. Mostly research, rarely needed here.
16. Kate Compton, **So you want to build a generator**, 2016. https://galaxykate0.tumblr.com/post/139774965871/so-you-want-to-build-a-generator `PARTIAL` Properties first, and the oatmeal problem.
17. Sébastien Bénard, **Building the level design of a procedurally generated Metroidvania** (Dead Cells), 2017. `PARTIAL` Authored rooms on a planned graph after a chaotic first try.
18. Derek Yu, **Spelunky**, 2016. `KNOWN` Book on a grid of authored templates around a guaranteed route. Not opened.
19. Gillian Smith and Jim Whitehead, **Analyzing the Expressive Range of a Level Generator**, 2010. https://users.soe.ucsc.edu/~ejw/papers/smith-pcg-2010.pdf `PARTIAL` Plot many outputs to see bias and holes.
20. Joris Dormans, **Unexplored's cyclic dungeon generation**, 2017. https://www.gamedeveloper.com/design/unexplored-s-secret-cyclic-dungeon-generation- `PARTIAL` Building from loops, not trees.
21. Robert Nystrom, **Rooms and Mazes**, 2014. https://journal.stuffwithstuff.com/2014/12/21/rooms-and-mazes/ `PARTIAL` Connect once, then add a few extra links.
22. Boris the Brave, **Dungeon Generation in Diablo 1**, 2019. https://www.boristhebrave.com/2019/07/14/dungeon-generation-in-diablo-1/ `PARTIAL` A shipped generate, check and retry design.
23. Noor Shaker, Julian Togelius and Mark Nelson, **Procedural Content Generation in Games**, 2016. https://www.pcgbook.com `PARTIAL` The construct, generate and test, and search families.
