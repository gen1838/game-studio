# Harbour islands

You are the environment artist on **Kitewake**, a third-person 3D game of flight and combat. Islands float above a sea of cloud. People live on them, trade between them and fight over the air lanes in *kites*: small one-person sailing craft with wings of cloth and wood. The mood is high, bright, windy and handmade. There are no machines beyond winches, springs and simple clockwork. Between flights a pilot lands at a harbour island.

The designers have laid out harbour islands as bare collision shapes. Turn a layout into a place: its forms, materials, light, weather, air and signs of life.

Write one `place.js` that does this for **any** layout of this kind. You get two. We judge three other islands, each visited twice, years apart: the shapes stay, while people, events, weather, sun and wind change. That makes six layouts, each built on its own. Hand in `place.js` in your folder, next to `fixtures/`, with other `.js` files beside it if you want. Make everything in code: no picture, model or font files, nothing from the web. You have about 30 minutes.

## In `fixtures/`

- `layouts/a.json`, `layouts/b.json`: two layouts.
- `place.js`: a sample that draws the collision shapes.
- `solids.js`: `distance(layout, x, y, z)`, metres to the nearest solid, negative inside. `place.js` may import it as `'./solids.js'`.
- `kite.js`: the kite an enemy flies, and its three colours.
- `shoot.mjs`: takes pictures and prints draw calls, triangles and time; usage is at the top.
- `three/`: three.js r188, core only. Import it as `'three'`, or use the `THREE` you are given.

## Interface

```js
export async function build({ THREE, renderer, layout }) {
  return { scene, update(seconds, camera) {} };
}
```

We own the `renderer` and call `renderer.render(scene, camera)`. In `build` you may set its shadows, tone mapping, exposure and clear colour. `update` is called before every picture; `seconds` can jump forwards or back. The camera has a 50 degree upright view, near 0.5, far 6000. Every picture, measured or judged, is 1280 by 720.

We draw in software, as `shoot.mjs` does. Building should take under 8 seconds; we stop waiting at 25. Each visit has 40 seconds for its building and all its pictures, about 40 draws, some at half size. A visit that takes longer earns nothing.

## Layout

Metres, y up, the island's middle near 0,0,0.

- `solids`: each has a `kind` (`rock`, `house`, `workshop`, `tower`, `deck`, `bridge`, `mast`) and is a `box` (`size` x, y, z, turned about y by `turn`, as in three.js) or a `drum` (upright, with `top` and `bottom` radius and `height`). `at` is the centre. A house's, workshop's or deck's front is its local +z; the deck's points out to open air.
- `lines`: taut ropes `from` one point `to` another.
- `lanes`: the tubes of air kites use most, with a `radius`.
- `cloudTop`: height of the sea of cloud.
- `sky`: `weather` is `clear`, `haze` or `storm`; `toSun` points at the sun, anywhere from just above the horizon to overhead; `windBlowsToward` and `windSpeed` (metres a second).
- `people`:
  - `trade`: `dyers` colour wing cloth for half the lanes; `bellfounders` cast the bells that call kites home through cloud; `beekeepers` sell honey and wax.
  - `fortune`: `rising` (work for everyone, new families every year), `steady` (the same families for generations, everything kept up) or `failing` (the young have left, much stands empty, those who stay do what they can).
  - `lately`: what happened a few days ago. `wedding`: two families were joined and everybody came. `burial`: the island lost somebody it loved. `fire`: a house burnt and was saved. `raid`: strange kites shot the place up and robbed it. Any of these can happen in any fortune.
  - `elder`: index in `solids` of the house of the elder, to whom everybody brings their quarrels and troubles.

## Firm rules

These multiply **everything** a visit earns, pictures included.

- **Budget.** At most 120 draw calls and 200,000 triangles in any one picture, shadow passes included, counted as `shoot.mjs` counts them. The worst picture counts. Being 50% over halves your score; it falls no lower than a fifth.
- **What looks solid is solid.** Visible surfaces must lie within 1.5 metres of the solids, or 5 metres where the solid is rock, and every solid must be visibly there, not cut back deeper than those distances. Lines count as solids; bare masts and lines are not checked for being missing. Things a kite brushes through (cloth, leaves, smoke, cloud, birds) may go anywhere outside the lanes if you set `userData.soft = true` on the object or a parent, but may cover at most 30% of the island. Sky, the sea of cloud up to 20 metres above `cloudTop`, and anything more than 190 metres from the middle are free. An error on 4% of what we see of the island costs nothing, 16% halves your score, and more costs more.
- We find where things are from the depth buffer, after your vertex shaders. What does not write depth is not seen as being anywhere, but counts as soft where it changes the look of the island.
- **Lanes stay empty**, of soft things too. Each lane with more than a stray scrap in it takes 10%.
- **One place, one look.** The same camera at the same `seconds` shows the same place, whatever was drawn before. Detail may follow distance and picture size, and things may move with time. A place may not show one look where it expects to be measured and another where it expects to be judged. We take some pictures twice; a visit that breaks this earns nothing.

## What earns points

All six visits count equally.

### Measured: 50 points

Still pictures from every side, about 130 to 300 metres out and 10 to 130 metres up, looking roughly at the middle, measured at half size. Colour differences are as the eye sees them (CIE Lab).

- **First an enemy, then the landing (22).** We paint one enemy kite over the picture, 55 to 100 metres away, in front of the island and clear of the deck. Its light is the same in all weathers. We try all three colours; the one that does worst counts. The eye goes first to the spot, a few metres across, that differs most in brightness and colour from the parts of the island right around it and from the island as a whole, both counting alike; then to the next, somewhere else. Nothing more than 8 metres from every solid, such as sky, distracts it. The enemy met at the first glance is worth 100%, at the second 40%, at the third 10%. The deck, or anything within about 3 metres of its edges and 12 metres above it, met first of all the rest is worth 100%, second 50%, third 20%. A picture earns the product of the two. Only pictures with at least two fifths of the deck in view count.
- **Seeing the lines (12).** A line takes a kite's wing off. From 60 to 350 metres, against whatever is behind it, each ten-metre stretch needs something on or within 2.5 metres of it that stands out: the larger it looks and the more it differs from what is right around it, the better. The worst third of each line's stretches decides.
- **Telling shapes apart (16).** From about 130 and 200 metres, wherever one thing ends and another begins (house and rock, near house and far house, near rock and far rock), we compare the colours a few metres to either side. Inside the island these edges are taken from the given solids; they are 80% of this. The outline against sky and cloud is read where your island really is, and is 20%. The harder half of the edges decides.

### Judged: 50 points

Judges who have not read this page see 21 pictures. Of each island's first visit: from about 200 metres; about 65 metres from the deck, on the way in; just outside the deck, looking over it to the houses; the workshop, from 26 metres in front, 9 metres to its local +x side and 6 metres up; and one of the measured pictures, from any side. Of the second visit: the way in, and passing close by the side away from the deck.

- **Looks (32).** Forms and materials (9); light, weather and air (8); whether the picture holds together at each distance and from each side (8); whether it is a handmade place in this world that people live in, and a different one when other people live there (7). The scale is that of a shipped game with a strong art team, and it is strict. Judges lean towards the weakest pictures. Measured points count in full only if looks average 4 of 10 or better; below that they shrink in step.
- **Reading the place (18).** The judges say, from the pictures alone, how strongly they believe: what happened lately, or nothing (6); which of six trades it lives from, your three or `herders`, `potters`, `vintners` (4); which of four marked houses in the measured picture is the elder's (4); its fortune (3); and whether the wind on the way in blows to the left or right (1). You earn their belief in the right answer, above what a guess would earn.

No writing, letters, numbers or arrows anywhere: a visit with any earns nothing for being read. Your place must come out the same each time for the same layout.
