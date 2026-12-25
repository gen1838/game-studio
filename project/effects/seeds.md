# Rising seeds

By `effects`, 2026-12-25. **Message:** warm air climbs here and takes your kite up. Gold and climbing belong to this alone.

**Files:** `kitewake/look/effects/seeds.gd`, `seeds.gdshader`. No textures; all made in code for this project.

## The drawing

Upright gold seeds, each under a small fan of five plumes. Between them long gold strokes climb, thick and round at the head, thin at the tail. Far away both keep a least size in pixels, and ink edges hold them against white. Fewer than 40 seeds stay a hint without strokes, as flight 2's washing line needs.

## Timing

All read game time; nothing starts or ends, it flows.

| | Full motion | Less motion |
|---|---|---|
| Climb | as fast as the air (8 m/s as a rule); seeds 15% more or less | half |
| Way round the column | 4.5 m up for one round | a third of the turning |
| Seed's swing and gust | 2.4 to 3.7 s | almost none |
| Column comes or goes (`there`) | one after the other | same |

## Hooks

- Environment, `sky/sky.gd`: `SeedsLook.column(foot, radius, height, lift, count)` in place of `AirSigns.warm(`. In the tree since 13:25, not saved yet.
- Round the camera: `effects.gd`, done.
- Practice flight (`flight/practice/motes.gd`): still its own seeds. Its sky must first set `kw_time`. Not asked yet.

## Checks

| Check | Result |
|---|---|
| In the game, flight 2, from about 600, 170 and 30 m | PASS by eye, `seeds-in-game.png`, private copy with the hook, before seeds and strokes became one mesh |
| White, pale and dark wall, 600 m; 17:18, 23:00; one second apart; less motion | PASS on a bench, `seeds-times.png`, final version |
| `there` at 1, 0.5, 0.15; six seeds; less motion | PASS on a bench, final version |
| Cost | One draw a column. 300 seeds: 1,880 triangles. Three columns at 250 m cover 7.2% of the picture |
| Draws in flight 2, lower street, with both hooks | 149, limit 150. Doorstep is still being rebuilt by environment |
| Developer check | PASS, 1 of 1. It does not test seeds |
| Column coming or going in a flight, less motion in the game, frame time, look in motion | NOT_RUN |
