# Lantern Run: save format

All versions are JSON text in browser `localStorage`, under the key `lantern-run-save`.

## Version 1

| Field | Meaning |
|---|---|
| `v` | 1 |
| `cleared` | list of finished level ids |
| `best` | best time for each level id, in simulation ticks. 0 while a level has been opened but not finished |

## Version 2

| Field | Meaning |
|---|---|
| `v` | 2 |
| `cleared` | list of finished level ids |
| `best` | best time for each level id, in simulation ticks. 0 while a level has been opened but not finished |
| `music` | volume, 0 to 1 |
| `reduceFlashes` | true or false |

## Version 3 (new)

```json
{
  "v": 3,
  "levels": { "cave-1": { "cleared": true, "bestMs": 30500 } },
  "settings": { "music": 0.8, "reduceFlashes": false }
}
```

`bestMs` is the best time in whole milliseconds, or `null` when there is none. `levels` holds every level id that the save mentions. Default settings are `music` 0.8 and `reduceFlashes` false.

## Module contract

```js
export const KEY = 'lantern-run-save';

// Called once when the game starts.
// Returns { save, status }. save is always a usable version 3 object.
// status is a short string for the menu. You define the values.
export function load(storage) {}

// Called when the player finishes a level.
// Marks the level cleared, keeps the faster time, and stores the result.
// Returns { save, stored }. stored is true only when the progress is really in storage.
export function record(storage, save, levelId, timeMs) {}
```

`storage` has `getItem(key)`, `setItem(key, text)` and `removeItem(key)`, with the same behaviour as `localStorage`. The module may use other keys that start with `lantern-run-`. The menu calls `record` with the `save` it got from `load` or from the previous `record`.
