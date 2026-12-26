# Keeping a 2D scene readable, with a small team

Read this when setting a scene's look, painting a background, or when players miss a ledge, hazard or enemy. Numbers in brackets are those in `references.md`.

## 1. Pick one core, then cut with it

Write one page before the first asset: a short synopsis, the feeling, and what the style refuses. *Darkest Dungeon* used such a page to judge features and cuts. It turned down pixel art, though popular, because it said "charming" and the game was bleak. The chosen loose line suited the theme and was cheaper to draw [31].

Test each idea against the page. If it only adds interest, leave it out.

## 2. Separate the layers

Work in this order. Stop when the scene reads.

1. **Mark the play layer in flat grey.** Paint over a real screenshot, never an empty canvas, so the art fits the level that exists [34].
2. **Lower background contrast.** *Super Time Force* painted bold backdrops first, then stepped contrast down and shifted them to pastel [33].
3. **Soften what cannot be touched.** Undefined edges for background, crisp edges for ground. Detail follows gameplay relevance [34].
4. **Give families different shapes.** Square ground and pickups against rounded characters separates them without colour [33].
5. **Add light last.** A glow or rim lifts an enemy off a busy wall [32]. Players also walk towards light, so light the way forward and nothing else [25].

Then check in greyscale, at play size, in motion.

## 3. Things that lie to the player

- A background shape that continues a ledge, so the edge looks further away than it is [34]
- A bright or unusual object with no function. Players assume it means something [34]
- Foliage drawn leaf by leaf. Paint it as one mass [34]
- Stepped diagonals in low resolution pixel art. They add noise, so one team went boxy and flat [33]
- Fog that is darker than the figures. Valve's accurate dark fog hid silhouettes, and lighter fog fixed it [25]
- Film grain over everything. It tired players, so Valve kept it to dark areas [25]
- Colour grading that dulls signals. Protect saturated health, danger and exits from it [25]

## 4. Colours when you have few

Shade towards a cool colour, not black. Keep the darkest darks and lightest lights for edges and highlights [24].

*Super Rad Raygun* used four shades and so had no colour left for "good" or "bad". It gave lighter enemies a meaning (they drop health) and drew in grey before tinting [35]. With few colours, decide what lightness means and never break it.

## 5. Where a small team saves

- A side view with reused parts, and a hard cap on visible equipment. *Darkest Dungeon* allowed two slots [31]
- General pieces. Hellman's highly specific background pieces did not reuse well [34]
- Texture over module seams, with light and contrast keeping it clear [32]
- Hand-painted light in two flat tones. Automatic normal maps made from height looked like plastic wrap [32]

## 6. Done when

- A new viewer traces every surface they can stand on from one still, then again in motion
- No background area next to a danger or ledge has stronger contrast than it
- Every bright object has a function you can name
- The scene passes with grading, fog and glow on, not only off

The last list is this studio's working test, not a finding from a source.
