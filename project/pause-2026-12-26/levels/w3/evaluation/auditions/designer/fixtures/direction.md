# Direction: Moth and Flame (approved)

**Feeling.** "I read the room and brought the right spell."

**Before each fight the player sees who is coming and equips one spell.** They keep it for the whole fight.

**Fight rules**

- A fight lasts 12 seconds.
- The player starts each fight with 120 energy. It does not refill by itself.
- A cast needs its full cost in hand. Any energy a spell pays back arrives after the cast.
- `max_casts_per_fight` is the most a spell can be cast in 12 seconds because of its cooldown.
- Every cast hits as many enemies as it can, up to `max_targets`. Enemies do not die early; score is total damage in the fight.

**Goal for this milestone.** Each of the three spells is the best choice in at least one of the three fights.

**Fixed for this milestone**

- Fan pays energy back when it hits. That is what the spell is about, and it stays.
- No new spells, enemies or systems.
- Change no more than two numbers, so we can tell what caused the result.
- The fight rules and the encounters stay as they are.
