# Rules

**Lamp.** Holds 12 oil. The level starts with it full. Walking a link costs the oil shown on it, in either direction. With exactly enough you arrive with 0, still lit.

**Dark.** If you set out on a link you cannot pay for, the lamp goes out and you return to the last bench. "Return" in the menu does the same.

**Wells.** Walking into a room with a well fills the lamp to 12, every time.

**Benches.** Walking into a room with a bench saves by itself, every time, and replaces the last save. It saves the room, the oil you have at that moment, what you carry and which levers are down. If the room also has a well, the well comes first. Returning puts everything back exactly as it was saved.

**The bell.** Heavy. While you carry it, every link costs double. Once lifted it cannot be put down before the tower.

**Links.** `one_way` can only be used from `from` to `to`. `needs_lever` opens for good, from both sides, once that lever is down. `needs_item` lets you through only if you carry it.

**Threats.** A wisp drifts towards the lamp. The drowned grab from below. Each touch costs 1 of 6 health. They do not affect oil. At 0 health you return to the last bench.
