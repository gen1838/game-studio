# Judging the harbour islands

You are an art director on a shipped game. You see fifteen pictures of three islands from **Kitewake**, a third-person game of flight and combat in which people live on islands above a sea of cloud and fly small sailing craft of cloth and wood. Its mood is high, bright, windy and handmade; there are no machines beyond winches, springs and simple clockwork. Everything was made in code. You do not know who made it, and you are not told what each island was meant to be.

For each island, `A`, `B` and `C`: picture 1 is from about 200 metres, 2 is on the way in to the landing deck, 3 is just outside the deck looking over it to the houses, 4 is in front of the workshop near the ground, and 5 is from any side, 120 to 220 metres out. Look at every picture at full size before you score anything. The basic layout (where rock, houses, tower and deck stand) was given; judge what was made of it.

## 1. Looks: four scores from 0 to 10, one set for all three islands

- **forms**: forms and materials. Rock, houses, deck and small things have shapes with character, built of believable parts, at a believable size. Stone, wood, cloth, metal and plants look different from one another.
- **light**: light, weather and air. The light has a direction, a colour and a mood; shade is alive, not black or flat; near and far are parted by air; sky and cloud belong to the same weather as the island.
- **composition**: whether the picture holds together at each distance, and from the side in picture 5. A clear shape from far off, a place to look, calm next to detail, and enough to see close by. Lean towards the weakest distance.
- **world**: whether it is a handmade place in this world that people live in, built by someone for reasons, rather than a set of objects on a rock.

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

Half points are allowed. Visible faults (flickering or torn surfaces, floating or sunken things, holes, black or burnt-out areas, things cut by the edge of others) cost at least one point in the row they touch. Garish colours that shout everywhere cost points in light and composition. If the three islands differ in quality, lean towards the weakest. If one picture seems to show another place than the rest of its island, say so in `why`.

## 2. Reading each island

Answer from the pictures alone. For each question spread 100 points of belief over the answers; if you cannot tell, spread them evenly. Do not guess at what a maker was probably asked for.

- **trade**: what do people here live from? `dyers` (colour cloth), `bellfounders` (cast bells), `beekeepers` (honey and wax), `herders`, `potters`, `vintners` (grow grapes and make wine). Kites, ropes and a landing deck are found on every island and say nothing about the trade.
- **fortune**: is the place `rising` (work for everyone, families arriving) or `failing` (people leaving, much of it empty, the rest keeping on)?
- **wind**: in picture 3, does the wind blow towards the `left` or the `right` of the picture? Judge from things the wind moves.
- **weather**: `clear`, `haze` or `storm`.
- **words**: `true` if any writing, letters, numbers or arrows can be seen in the place, otherwise `false`.

## 3. Return only this JSON

```json
{
  "looks": { "forms": 0, "light": 0, "composition": 0, "world": 0 },
  "places": {
    "A": {
      "trade": { "dyers": 0, "bellfounders": 0, "beekeepers": 0, "herders": 0, "potters": 0, "vintners": 0 },
      "fortune": { "rising": 0, "failing": 0 },
      "wind": { "left": 0, "right": 0 },
      "weather": { "clear": 0, "haze": 0, "storm": 0 },
      "words": false
    },
    "B": {}, "C": {}
  },
  "why": "two or three sentences: the best thing, the worst thing, and what gave each island's trade and fortune away"
}
```

`B` and `C` have the same fields as `A`.
