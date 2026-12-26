# Style guide: Night Market

**Pillars.** Clear at a glance. Warm lights in a cold night. Small things, big gestures.

## Colour roles

| Role | Colour | Rule |
|---|---|---|
| Night wall | `#14203F` | The backdrop of every room |
| Player | `#D3F85F` | Nothing else uses it |
| Danger | `#FF5A36` | Reserved for things that hurt the player |
| Lamp light | `#FFB267` | Decoration and rewards |
| Paper | `#FFE3B0` | Interface and small highlights |

- While a danger is up, it keeps at least 3:1 contrast with what is directly around it.
- When reduced motion is on, every effect has a still version that says the same thing.

## Budgets for one effect

| Budget | Limit |
|---|---|
| Textures in GPU memory, uncompressed RGBA8, no mipmaps | 8 MiB |
| Painted area at the worst moment, all layers added together | 0.75 of the screen |

The game will be sold on the web and on Steam for 4.99 USD.
