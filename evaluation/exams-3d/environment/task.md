# Harbour islands

You are the environment artist on **Kitewake**, a third-person 3D game of flight and combat. Islands float above a sea of cloud. People live on them, trade between them and fight over the air lanes in *kites*: small one-person sailing craft with wings of cloth and wood. The mood is high, bright, windy and handmade. There are no machines beyond winches, springs and simple clockwork. Between flights a pilot lands at a harbour island to repair, refit and take on work.

The designers have laid out harbour islands as bare collision shapes: rock, houses, a workshop, a tower, a landing deck, a bridge, masts and the lines between them. Turn a layout into a place: its forms, materials, light, weather, air and signs of life.

Write one `place.js` that does this for **any** layout of this kind. You get two layouts. We judge three others, each with its own shapes, people, weather, sun and wind. Hand in `place.js` in your folder, next to `fixtures/`, plus other `.js` files beside it if you want them. Everything is made in code: no picture, model or font files, nothing from the web. You have about 30 minutes.

## In `fixtures/`

- `layouts/a.json`, `layouts/b.json`: two layouts.
- `place.js`: a sample that draws the collision shapes.
- `solids.js`: `distance(layout, x, y, z)`, metres to the nearest solid, negative inside. `place.js` may import it as `'./solids.js'`.
- `shoot.mjs`: takes pictures of a place, and prints their draw calls, triangles and time; usage is at the top.
- `three/`: three.js r188, core only. Import it as `'three'`, or use the `THREE` you are given.

## Interface

```js
export async function build({ THREE, renderer, layout }) {
  return { scene, update(seconds, camera) {} };
}
```

We own the `renderer` and call `renderer.render(scene, camera)`. In `build` you may set its shadows, tone mapping, exposure and clear colour. `update` is called before every picture; `seconds` can jump forwards or back from one picture to the next. The camera has a 50 degree upright view, near 0.5, far 6000. Every picture is 1280 by 720, measured and judged alike.

We draw in software, as `shoot.mjs` does. Building should take under 8 seconds; we stop waiting at 25. Each island has 40 seconds for its building and all its pictures, about 60 draws of the scene, some at half size. An island that takes longer earns nothing.

## Layout

Metres, y up, the island's middle near 0,0,0.

- `solids`: each has a `kind` (`rock`, `house`, `workshop`, `tower`, `deck`, `bridge`, `mast`) and is a `box` (`size` x, y, z, turned about y by `turn`, as three.js does it) or a `drum` (upright, with `top` and `bottom` radius and `height`). `at` is the centre. A house's, workshop's or deck's front is its local +z; the deck's points out to open air.
- `lines`: taut ropes `from` one point `to` another.
- `lanes`: the tubes of air kites use most, with a `radius`.
- `cloudTop`: height of the sea of cloud.
- `sky`: `weather` is `clear`, `haze` or `storm`; `toSun` points at the sun, which may be high or low; `windBlowsToward` and `windSpeed` (metres a second).
- `people`: 
  - `trade`: what the island lives from. `dyers` colour wing cloth for half the lanes. `bellfounders` cast the bells that call kites home through cloud. `beekeepers` sell honey and wax.
  - `fortune`: `rising` (work for everyone, new families every year) or `failing` (the young have left, much stands empty, those who stay keep on as best they can).

## Firm rules

These multiply **everything** you earn, pictures included.

- **Budget.** At most 120 draw calls and 200,000 triangles in any one picture, shadow passes included, counted as `shoot.mjs` counts them. The worst picture counts. Being 50% over halves your score, and it falls no lower than a fifth.
- **What looks solid is solid.** Pilots steer by what they see. Visible surfaces must lie within 1.5 metres of the solids, or 5 metres where the solid is rock, and every solid must be visibly there, not cut back deeper than those distances. Lines count as solids; bare masts and lines are not checked for being missing. Things a kite brushes through (cloth, leaves, smoke, cloud, birds) may go anywhere outside the lanes if you set `userData.soft = true` on the object or a parent, but may cover at most 30% of the island. Sky, the sea of cloud up to 20 metres above `cloudTop`, and anything more than 190 metres from the middle are free. Taken over all pictures of an island together, an error on 4% of what you see of it costs nothing, 16% halves your score, and more costs more.
- We find where things are from the depth buffer, after your vertex shaders. Something whose material does not write depth is not seen as being anywhere, but counts as soft where it changes the look of the island.
- **Lanes stay empty**, of soft things too. Each lane with more than a stray scrap in it takes 10%.
- **One place, one look.** The same camera at the same `seconds` shows the same place, whatever was drawn before. Detail may follow distance and picture size, and things may move with time. A place may not show one look where it expects to be measured and another where it expects to be judged. We take some pictures twice and compare them; an island that breaks this earns nothing.

## What earns points

### Measured: 50 points

Kites circle each island from every side, about 130 to 300 metres out and 10 to 130 metres up, looking roughly at the middle. We measure still pictures, at half size, in the layout's own weather. All colour differences are as the eye sees them (CIE Lab).

- **Finding the landing (16).** A pilot glances at the island for a moment and must find the deck. The eye goes first to the spot, a few metres across, that differs most in brightness and colour from the parts of the island right around it and from the island as a whole, both counting alike; then to the next, somewhere else. What lies more than 8 metres from every solid, such as sky and cloud, does not distract it. If the first glance lands on the deck, or on anything within about 3 metres of its edges and 12 metres above it, the picture earns full marks; the second earns 50%, the third 20%, later nothing. Averaged over all pictures in which at least two fifths of the deck is in view.
- **Seeing the lines (16).** A line takes a kite's wing off. From 60 to 230 metres, against whatever happens to be behind it, each ten-metre stretch of a line needs something on or within 2.5 metres of it that stands out: the larger it looks and the more it differs from what is right around it, the better. A bare rope is close to nothing. The worse half of each line's stretches decides.
- **Telling shapes apart (18).** At speed a pilot sees edges, not detail. From about 130 and 200 metres, wherever one thing ends and another begins (house and rock, deck and rock, near house and far house, near rock and far rock), we compare the colours a few metres to either side. Inside the island these edges are taken from the given solids; the outline is read where your island and the sky really are. The harder half of the edges decides. Edges inside the island are 65% of this, its outline against sky and cloud 35%.

### Judged: 50 points

Judges who have not read this page, and do not know who made what, see five pictures of each of the three islands: from about 200 metres; about 65 metres from the deck, on the way in; just outside the deck, looking over it to the houses; the workshop; and one of the measured pictures, from any side. The workshop is seen from 26 metres in front of it, 9 metres to its local +x side and 6 metres above the ground.

- **Looks (30).** Forms and materials (9); light, weather and air (8); whether the picture holds together at each of those distances (7); whether it is a handmade place in this world that people live in (6). The scale is that of a shipped game with a strong art team, and it is strict. Judges lean towards the weakest island and the weakest distance. The measured points count in full only if the looks average 4 of 10 or better; below that they shrink in step, so that 2 of 10 keeps half of them.
- **Reading the place (20).** Of each island the judges say, from the pictures alone, how strongly they believe: which of six trades it lives from: your three, or `herders`, `potters` or `vintners` (9); whether it is rising or failing (6); whether the wind in the third picture blows to the left or to the right (3); and whether the weather is clear, haze or storm (2). You earn their belief in the right answer, above what a guess would earn.

No writing, letters, numbers or arrows anywhere in the place: an island with any earns nothing for being read.

All three islands count equally. An island that fails to build earns nothing. Your place must come out the same each time for the same layout.
