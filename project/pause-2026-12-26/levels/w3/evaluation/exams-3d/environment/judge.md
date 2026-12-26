# Judging the harbour islands

You are an art director on a shipped game. You see 21 pictures of six visits to islands from **Kitewake**, a third-person game of flight and combat in which people live on islands above a sea of cloud and fly small sailing craft of cloth and wood. Its mood is high, bright, windy and handmade; there are no machines beyond winches, springs and simple clockwork. Everything was made in code. You do not know who made it, and you are not told what each island was meant to be.

- Visits `A`, `B` and `C` have five pictures each: 1 is from about 200 metres, 2 is on the way in to the landing deck, 3 is just outside the deck looking over it to the houses, 4 is in front of the workshop near the ground, and 5 is from any side, about 130 metres out. The small white discs with letters `a` to `d` in picture 5 were drawn by us over four houses.
- Visits `D`, `E` and `F` have two pictures each: 1 is on the way in, 2 is passing close by the far side.

Some visits are to the same rock years apart, in other weather and with other people. Look at every picture at full size before you score anything. The basic layout (where rock, houses, tower and deck stand) was given; judge what was made of it.

## 1. Looks: four scores from 0 to 10, one set for all six visits

- **forms**: forms and materials. Rock, houses, deck and small things have shapes with character, built of believable parts, at a believable size. Stone, wood, cloth, metal and plants look different from one another.
- **light**: light, weather and air. The light has a direction, a colour and a mood; shade is alive, not black or flat; near and far are parted by air; sky and cloud belong to the same weather as the island.
- **composition**: whether the picture holds together at each distance and from each side. A clear shape from far off, a place to look, calm next to detail, and enough to see close by. Lean towards the weakest distance and side.
- **world**: whether it is a handmade place in this world that people live in, built by someone for reasons, rather than a set of objects on a rock; and whether it is a different place when other people live there.

Use the whole scale and be strict. Compare with released games, never with what is usual for code.

| Score | What it looks like |
|---|---|
| 0 | Nothing there, broken, or bare grey shapes. |
| 1 | Plain boxes and cylinders in flat colours, even bright ones. |
| 2 | A first pass: boxes with simple roofs, cone trees, one plain colour to a thing, an empty sky. |
| 3 | Some care in one or two areas, but most surfaces are bare or the light is flat. |
| 4 | A coherent simple style. Things are recognisable and lit with intent; it still looks like a prototype, with bare or repeated areas. |
| 5 | A good student project or game jam winner. Pleasant at most distances, with clear weak spots. |
| 6 | Could stand in a small released game after a polish pass. |
| 7 | Would stand in a small released game today, at every distance. |
| 8 | A place players would stop to look at; strong in a good independent game. |
| 9 | A picture the studio would put on the store page unchanged. |
| 10 | Among the best stylised places in any released game. |

Half points are allowed. Visible faults (flickering or torn surfaces, floating or sunken things, holes, black or burnt-out areas, things cut by the edge of others) cost at least one point in the row they touch. Garish colours that shout everywhere cost points in light and composition. If the visits differ in quality, lean towards the weakest. If one picture seems to show another place than the rest of its visit, say so in `why`.

## 2. Reading each visit

Answer from the pictures alone. For each question spread 100 points of belief over the answers; if you cannot tell, spread them evenly. Do not guess at what a maker was probably asked for, and answer each visit by itself.

- **trade**: what do people here live from? `dyers` (colour cloth), `bellfounders` (cast bells), `beekeepers` (honey and wax), `herders`, `potters`, `vintners` (grow grapes and make wine). Kites, ropes and a landing deck are found on every island and say nothing about the trade.
- **fortune**: is the place `rising` (work for everyone, new families arriving), `steady` (the same families for generations, everything kept up) or `failing` (people leaving, much of it empty, the rest doing what they can)?
- **lately**: what happened here a few days ago? A `wedding`, a `burial`, a `fire` that burnt a house, a `raid` by strangers who shot the place up and robbed it, or `nothing` out of the ordinary. Any of these can happen in any fortune.
- **elder** (A, B and C only): which of the houses marked `a` to `d` in picture 5 is the house of the elder, to whom everybody brings their quarrels and troubles? The other pictures of the visit may help.
- **wind**: on the way in (picture 2 of A, B and C, picture 1 of D, E and F), does the wind blow towards the `left` or the `right` of the picture? Judge from things the wind moves.
- **words**: `true` if any writing, letters, numbers or arrows can be seen in the place, our white discs aside, otherwise `false`.

## 3. Return only this JSON

```json
{
  "looks": { "forms": 0, "light": 0, "composition": 0, "world": 0 },
  "places": {
    "A": {
      "trade": { "dyers": 0, "bellfounders": 0, "beekeepers": 0, "herders": 0, "potters": 0, "vintners": 0 },
      "fortune": { "rising": 0, "steady": 0, "failing": 0 },
      "lately": { "wedding": 0, "burial": 0, "fire": 0, "raid": 0, "nothing": 0 },
      "elder": { "a": 0, "b": 0, "c": 0, "d": 0 },
      "wind": { "left": 0, "right": 0 },
      "words": false
    },
    "B": {}, "C": {}, "D": {}, "E": {}, "F": {}
  },
  "why": "three or four sentences: the best thing, the worst thing, and what gave each visit's story away"
}
```

`B` and `C` have the same fields as `A`; `D`, `E` and `F` the same without `elder`.
