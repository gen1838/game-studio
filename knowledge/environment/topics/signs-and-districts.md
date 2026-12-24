# Signs and districts

Open this for towns, shops, streets, posters, or any place where the same building is used many times. Numbers in brackets point to `../references.md`. Most of it comes from James Taylor's account of dressing the city in Saints Row (2022) [72].

## Why signs come first

A sign is the cheapest way to make two copies of a building into two places. It also tells players where they are. Plan signs with the blockout, not as a last coat. Taylor's studio tried it as a side job for several artists, and it failed because nobody saw the whole. One person must own it.

## Plan

1. **Name the districts.** One line each: who lives here, how rich, how old.
2. **Rate them.** Give each area a quality number, and each invented brand one too. Stock an area only with brands within one step of its rating. Main roads sit a step higher than back streets.
3. **Set three landmark ranges.** Distant (seen over roofs), district (seen across a square), local (this corner). Each street needs at least a local one.
4. **Set three effort tiers.** Gold is for headquarters and main missions, with custom props. Silver is for key conversations and some landmarks. Everything else is bronze and gets the cheapest sign. Golds placed close together broke the memory budget.
5. **Take a screenshot of every block before dressing it.** Write on it what is missing. Pick one or two walls to be made memorable.

The first block took Taylor almost a week. Near the end he did up to five a day. Expect that curve, and do not schedule from the first one.

## Build cheaply

- **Small parts, many signs.** Panels, posts, frames and letters. A mall sign took 15 to 30 minutes from a kit. A sheet of generic letters alone looked cheap and unfinished.
- **One material for most signs.** A single shader that fakes raised letters from a grey mask covered about 70 percent of the city's signs.
- **Posters.** Put four on one sheet. Print dots over the image let the texture be small and still look sharp.
- **Murals.** A few background patterns times a few foreground shapes gives many results.
- **Vary by position.** Choose the image and the dirt from the world position, so copies differ with no extra work.

In a 2D game the same plan works: one `sign(shape, colours, text, wear)` function, a list of brands, and a district rating.

## Make them readable

- Signs are scenery. Keep them below play in contrast. Vary the hue and hold the brightness steady [3].
- Never use the reserved gameplay colour on a sign.
- Say it with an icon as well as words: a loaf, a key, a fish. It survives distance and translation.
- If the text must be read to play, it belongs to UX and localisation.

## Names and rights

- Keep one shared list: brand, what it sells, rating, files, where used, checked by whom. Taylor's team tracked over 400 brands this way.
- Agree names with the writer early. One shopping centre ended up with two names, and the city map had to explain it. A shared chat channel for names fixed the cause.
- Search each invented name before use, and ask the owner about anything close to a real company. Real brands need permission.
- Record the font licence.

## Checks

- Cover the buildings and look only at the signs. Can you still name the district?
- No brand sits more than one step from its area's rating.
- The same sign does not appear twice in one view.
- Every brand is in the list with its rights noted.
- The greyscale test still passes with all signs on.
