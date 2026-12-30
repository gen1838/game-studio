# Flight 20: Everyone Wants Metal

By `designer`, 2026-12-30. **Decided: design A, with 10 s from whistle to theft.** Its trial passed (npc, simulated, open sky, 5 fights a line). Not yet flown in the real flight, and by no person. B goes in only if A does not work in the flight file by **31 December, 12:00 UTC**.

| 10 s | Home without losing a wave | Thieves stopped | Median time |
|---|---|---|---|
| Clumsy | 3 of 5 | 44 of 73 | 290 s |
| Beginner | 5 of 5 | 52 of 60 | 268 s |
| Expert | 5 of 5 | 50 of 60 | 278 s |

With 8 s the beginner managed 3 of 5. The weak place is ahead of Ilka, where the thief whistles behind the player's back: beginners stopped 16 of 24 from there, 36 of 36 from beside or behind her. So every wave starts with the player 60 m behind her, and the hint says to stay there. Straight behind and 20 m above, Tam's kite hid her (picture by levels B); now being tried: 15 m to the left, 5 m above. The whole flight takes about 6 minutes without a lost wave (levels B, simulated); limit with restarts: 9.

## What was tried (npc, simulated)

| Raiders | Result |
|---|---|
| From behind and above, whistle 3.5 to 8 s | Even a defender without delay or error stopped at most 13 of 36: turning round and climbing takes too long |
| From ahead and below, each once, 4 s | The same defender 36 of 36, expert 49 of 60, but beginner 26 of 138 and clumsy 13 of 158: the raider is near for only about a second |

So the raider has to stay near, in front of the player, for long enough. That is npc's idea.

## A. The last design

1. **The raiders fly ahead of Ilka, her way, and let themselves drop back to her.** She flies 22 m/s, they about 17. A kite stalls at 14, so they cannot be slower.
2. **They do not shoot. They steal.** Shooting backwards would be new and odd, and the texts already sound like stealing: "Somebody's leaning." "Get off her kite!" "Dropped a saucepan."
3. **Four in a wave, one behind the other,** the first 120 m ahead of her, then 90 m apart, sides by turns. She reaches one about every 18 s. All are in sight from the start, and whoever flies ahead may strike first.
4. **Pennant and whistle at 45 m ahead of her.** The raider settles 14 m beside her, at her height. **10 s after the whistle** he tears something off.
5. **One hit at any time before that, and he flies home** with nothing.
6. **Nobody hits him in time:** a third of her hull, and he leaves for good. At the third in one wave she falls. Full again after each wave.
7. **Three waves,** 25 s apart, each a checkpoint. In all about 4 to 5 minutes.
8. The player's bolts never harm Ilka. Raiders never attack the player. "Time to dodge: longer" lengthens the 10 s.

**No new manoeuvre:** keeping a place beside a kite, and braking to drop back to it, is `Partner.steer` from flight 21 (`kitewake/flight/partner.gd`). The hull in thirds, the restart and "one hit, he flies home" exist already.

| Limit | Trial, of 5 | In the finished flight, of 20 |
|---|---|---|
| Beginner home without losing a wave | **4** | 14 |
| Clumsy | 2 | 8 |
| Expert | 5 | 19 |
| Nobody there | 0 | 0 |

**Texts** (narrative): goal stays. Hint: "Stay behind {ilka}. They drop back to steal." 110: "{ilka}! Right in front of you!" 120: "Yes. Lovely view." 130 comes when the first thief is over, 140 and 180 at the first and second theft. Unused: hint 2, 170, 220, 230.

## B. The fallback

Ordinary raiders attack **the player** beside Ilka. Nothing in it is new, so its rules need no trial, only the usual check of a finished flight.

1. **Two waves of two raiders,** gannet and wren, taking turns as in the other flights, with their usual numbers and two thirds of their hull. The second wave comes 25 s after the first. Each is a checkpoint.
2. **Ilka cannot fall and nobody attacks her.** She flies on and notices nothing.
3. **If a raider is still flying 75 s after his wave began,** he takes a saucepan and leaves: line 180, no hull lost, and the flight goes on.
4. Only the player can fall, as in every fight.
5. **Texts:** goal stays. Unused: both hints, 130, 140, 150, 190, 220, 230. "Tam's kite is full of holes" and "Quiet trip" fit even better.
6. **Lost:** the special idea of this flight, and its second turn.

## Accepted either way

- Height matters little in A. That flight teaches "a busy pilot is open to you"; others teach climbing.
- The second turn (third wave at the top of her column) falls away. That leaves 9 of 15.