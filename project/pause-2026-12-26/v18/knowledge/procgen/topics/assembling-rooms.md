# Assembling levels from hand made rooms

Read this when a level is built from authored pieces: dungeons, roguelikes, runners, platformers. Source numbers refer to `../references.md`. Points without a number are studio practice.

## 1. Choose how much to generate

| Way | Choose when | Price |
|---|---|---|
| **Shuffle whole rooms** | Few rooms, players should learn and improve on them. White Knuckle does this on purpose: first read the route, later perfect it, with new rooms entering early areas as the player progresses [31] | Players recognise rooms. Build more, or vary the inside |
| **Rooms on a planned graph** | A journey with a goal, shops, secrets. Dead Cells [17] | Graph and tags to maintain |
| **Rooms in a maze** | Exploring in any direction. Eldritch [24] | Every room must fit its neighbours |
| **Noise plus repair rules** | Open ground, digging. Deep Rock Galactic: Survivor [30] | Little authored drama |

The larger the building block, the more control you have and the sooner players see it again [28]. Default to rooms on a graph.

## 2. Plan the route first

**A sequence.** Warframe writes a level as a string of block types, such as Start, Connector, Intermediate, Connector, Objective, then picks a block for each [26]. Easy to write, test and pace.

**A graph per area.** Dead Cells designers fix entrance, exit, length, number of special rooms and how maze-like it is. Ramparts are straight, sewers tangled. Only then are matching rooms drawn at random [17]. Areas differ because their graphs differ, not only their art.

**A loop.** Unexplored starts with two routes between start and goal, and puts a pattern inside: a lock on one side, its key on the other, or a short dangerous way against a long safe one [20]. Locks need not be doors; lava and a potion do the same job.

## 3. Make every pair fit

- **Agree a safe opening.** In Eldritch every module must be open in at least one fixed region of each linked side, so any two connect. Openings outside it are allowed and make balconies and ruins nobody planned [24].
- **Place the special rooms first**, then let the generator fill round them. Searching a finished layout for a spot that suits a shop may fail [24].
- **One or two kinds of doorway** per template [26].
- **Avoid errors rather than recover from them.** Returnal placed freely shaped rooms, tested for overlap and rewound. One of its *better* layouts took 31 tries, and many inputs ran for 30 seconds to two minutes with no result [25]. A grid, or room sizes that are multiples of one unit, removes most overlaps.
- If you rewind, count it. Bends cause most trouble; straight rooms create distance [26].

## 4. How many rooms

- **By use.** Run the generator 10,000 times and count how often each door pattern appears. If one appears N times in a level on average, build N rooms for it, at least one. Eldritch had about 60 a world and 250 in the first release [24].
- **By share.** One level should use about 15 to 20% of its pool [26]. For a 12 room level that means 60 to 80 rooms.

These are two studios' rules of thumb. For a small game, cut the number of door patterns before you order more rooms (studio reading). Turning and mirroring stretches the pool, but mirrored text reads backwards [24].

## 5. Tags and decks

Mark each room with tags and ask for "medieval corridor, spooky if possible" [27].

1. **Check every request before release.** Write a tool that lists all requests the game can make and proves that each has an answer. Run it with the tests. The author's team never shipped a broken dungeon again after this.
2. **Keep special rooms out of ordinary requests.** Asking for "medieval" sometimes returned entrances or boss rooms. Give ordinary rooms a tag such as `middle`.
3. **Optional tags are yes or no.** Best-match scoring makes it hard to say why a room was chosen.
4. **Deal, do not roll.** Shuffle the matching rooms, use each once, then shuffle again. When one place needs three, draw all three before any goes back, or two doors lead to the same room.
5. Show which tags are thin. One spoken line repeats more noticeably than one wall.

## 6. When it is too slow, store it

Returnal never generates a layout on the player's machine. It ships 1,000 or more finished layouts for each combination of area and story state and picks one [25]. The team called this something they should have had from the first day, because a stored layout can also go into a crash report, a test or a daily challenge.

For a browser game this often wins: a layout as room ids and positions is small, so a thousand cost little. The seed then chooses a layout.

**Hash only what shapes the layout.** In Returnal, moving one object inside any room gave every seed a new layout, so bugs could not be repeated in the next build [25]. Build the version from room sizes, doors and tags, not from the whole file.

## 7. Checks

- Every request the templates can make has at least two answers, one for special rooms.
- 1,000 seeds: no overlap, no open door left, rewinds per layout below the limit.
- Share of the pool used in one level, and how many rooms two levels in a row have in common.
- Move a decoration: stored layouts stay the same. Move a door: the version changes.
