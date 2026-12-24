# Generator, as shipped to testers

```
MAX_ATTEMPTS = 5

function dailyMap(day, settings):
    seed = 4100 + day
    for attempt in 0 .. MAX_ATTEMPTS - 1:
        rng = Rng(seed + attempt)
        biome = pick(rng, [reef, pine, ash, fen])        // equal chance
        map = layIslands(rng, biome)
        placeGates(rng, map)
        placeDecor(rng, map, settings.decorDensity)      // one draw for each decor item
        placeKeys(rng, map)
        if validate(map): break
    log(day, seed, attempt + 1, map)
    return map

function validate(map):
    // depth first search over the orders in which gates can be opened
    return islandsConnect(map) and someOrderReaches(map, map.lighthouse)
```

- `Rng(n)` always gives the same numbers for the same `n`.
- `settings.decorDensity` is 0.3 on low, 0.6 on medium and 1.0 on high. The log below comes from the test server, which uses medium.
