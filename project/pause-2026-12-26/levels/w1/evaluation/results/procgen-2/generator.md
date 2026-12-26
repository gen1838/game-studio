# Corrected generator

Pseudocode, not run. `Rng`, `layIslands`, `placeGates`, `placeKeys`, `placeDecor` and `islandsConnect` keep their current meaning.

```
GENERATOR_VERSION = 2
SEASON_DAYS  = 365
MAX_ATTEMPTS = 30
BIOMES = [reef, pine, ash, fen]
STREAM_BIOME = 1
STREAM_RULES = 2                      // islands, gates, keys
STREAM_DECOR = 3
FALLBACK = { day: stored map }        // filled from releaseCheck, see below

function dailyMap(day, settings):     // day is 1, 2, 3 ... and the same for everyone
    biome = biomeFor(day)             // fixed before any retry
    map = none
    attempts = 0

    for attempt in 0 .. MAX_ATTEMPTS - 1:
        attempts = attempt + 1
        rng = Rng(seedFor(day, attempt, STREAM_RULES))
        candidate = layIslands(rng, biome)
        placeGates(rng, candidate)
        placeKeys(rng, candidate)
        if validate(candidate):
            map = candidate
            break

    usedFallback = (map is none)
    if usedFallback:
        map = copy(FALLBACK[day])     // never the last failed attempt

    // Looks come last, from their own stream. They must not change islands, gates or keys.
    placeDecor(Rng(seedFor(day, 0, STREAM_DECOR)), map, settings.decorDensity)

    log(GENERATOR_VERSION, day, attempts, usedFallback, map)
    return map

function biomeFor(day):
    // each block of 4 days holds each biome once, in a shuffled order
    block = floor((day - 1) / 4)
    order = shuffle(Rng(seedFor(block, 0, STREAM_BIOME)), BIOMES)   // Fisher-Yates, on a copy
    return order[(day - 1) mod 4]

function seedFor(index, attempt, stream):
    // different inputs give different n, and mix32 keeps them different
    n = (index * 64 + attempt) * 4 + stream
    return mix32(n)

function mix32(n):                    // unsigned 32 bit; multiply keeps the low 32 bits
    n = n xor (n >>> 16);  n = n * 0x85ebca35
    n = n xor (n >>> 13);  n = n * 0xc2b2ae35
    return n xor (n >>> 16)

function validate(map):
    // true only if no order of gates can leave the player stuck
    if not islandsConnect(map): return false
    seen = empty set
    return neverStuck(map, {}, seen)

function neverStuck(map, opened, seen):
    if opened in seen: return true    // already checked, or the search would have stopped
    add opened to seen

    reached = places joined to map.landing through gates in opened
    if map.lighthouse in reached: return true          // won; closed gates do not matter

    held = (sum of keys on reached places) - size(opened)
    if held == 0: return false                         // stuck: no key left

    choices = gates not in opened with at least one end in reached
    if choices is empty: return false                  // stuck: nothing to open

    for gate in choices:                               // every choice must be safe
        if not neverStuck(map, opened + gate, seen): return false
    return true
```

The set of open gates is a complete state: it fixes the places reached and the keys held, whatever the order. Each step opens one more gate, so the search always ends. With 5 gates, the most in the log, there are at most 32 states.

A gate between two places already reached still counts as a choice, because it can waste a key.

## Release check

Run this offline for the whole season. Any failure blocks the release.

```
function releaseCheck():
    for day in 1 .. SEASON_DAYS:
        for density in [0.3, 0.6, 1.0]:
            maps[density] = dailyMap(day, {decorDensity: density})
        require rules(maps[0.3]) == rules(maps[0.6]) == rules(maps[1.0])
        require validate(maps[0.6]) and maps[0.6].biome == biomeFor(day)
        require rules(maps[0.6]) differs from every earlier day
    require each biome on 91 or 92 days
    report attempts by biome, worst day, fallback days, share of maps with view gates
```

`rules(map)` is the map without decor: biome, islands, bridges, gates, keys, landing and lighthouse.

If a day fails all 30 attempts it will do so on every device, so the check finds it now. Add a map of the right biome for that day to `FALLBACK`, then run again. The release cannot pass with one missing. Repeat the check before any season beyond day 365.

## What changed

| Change | Fixes |
|---|---|
| Seed from day, attempt and stream | Days 3 and 4, 7 to 9, and 12 and 13 sharing a map |
| Decor last, in its own stream | Keys moving with the graphics setting |
| Biome set by schedule, kept through retries | Reef at 36% and ash at 10% |
| Every order must win | Days 2 and 10 |
| Stored fallback | Failed maps shipping after the last attempt |

## Constants

| Constant | Value | Why |
|---|---|---|
| `MAX_ATTEMPTS` | 30 | 250 / 6 allows 41 at most. The log also shows 7 ms, and 30 x 7 = 210 ms leaves 40 ms for decor, the wider check and slow moments |
| Block length | 4 days | One of each biome. 365 days give 91 or 92 each, about 25%. A biome appears at most twice in a row |
| 64 in `seedFor` | above 30 | Attempts of one day cannot run into the next |
| 4 in `seedFor` | above 3 | Room for streams 1 to 3; starting at 1 avoids a zero seed |
| `mix32` numbers | MurmurHash3 finaliser | Spreads close inputs apart, and is one to one, so seeds cannot collide |
| `GENERATOR_VERSION` | 2 | Any later change to output needs a new number, starting on a future day |

The old limit of 5 would fail once ash is scheduled: 0.76^5 = 25% of ash days would run out of attempts.

The limit of 30 depends on pass rates that **must be measured again** with the new `validate`. For 92 ash days:

| Ash pass rate | A day runs out | Fallback days a season |
|---|---|---|
| 24% (old check, the upper limit) | 0.03% | 0.02 |
| 15% | 0.8% | 0.7 |
| 10% | 4.2% | 3.9 |

If ash falls to about 10% or less, change `placeKeys` to put more keys near Landing. Do not raise the limit past the time budget, and never stop on a clock: a slow phone would then get a different map.

## Assumptions to confirm

- `Rng` accepts any unsigned 32 bit number and gives the same results on every device.
- Decor never blocks a route. If it can, it is part of the rules and may not depend on settings.
- `day` comes from one shared calendar, not the phone's own clock.
- Gates can be opened from either side.
