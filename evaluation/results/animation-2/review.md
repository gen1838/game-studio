# Movement and dust before the race update

The race and the pony are not ready with the current files. The worst problem is that the race dust deletes the finish marker. The jump does start late, but playing it at 1.5 times the speed would leave it late and break the landing, so I fixed it another way. `locomotion.json` and `effects.json` are ready to use. `clips.json` needs one small edit (point 5). All of this is worked out from the files; nobody has watched it in motion yet.

## What to change

**1. The finish marker disappears just after the start.** Eight galloping riders each make 7.5 hoofbeats a second (at the corrected gallop rate in point 3). With 14 particles a beat, each lasting 1.2 s, that is about 1,008 live dust particles. The limit is 400. When the pool is full the oldest particle goes first, and the marker's 20 are the oldest. At full gallop the pool fills in about half a second, and the marker never comes back.

- **Change:** hoof dust `particles` 14 to 7, and `life_s` 1.2 to 0.5.
- **Result:** at most 4 puffs a rider are alive at once: 8 × 4 × 7 = 224, plus the marker's 20, makes 244. If all eight rode the pony, the peak would be 356.
- **Follow-up for the programmer:** give the marker its own pool, or never remove it. Until then, any new effect that fills the pool can delete it again.

**2. The jump is late because of the crouch, not the speed.** The game lifts the horse on the button press, but the clip crouches for 9 frames first. The time in the air already matches: 24 frames at 30 a second is 0.8 s.

| | Take-off pose (game: 0 s) | Landing pose (game: 0.8 s) |
|---|---|---|
| Now | 0.3 s late | 0.3 s late |
| At 1.5 times | 0.2 s late | 0.067 s early, with landing dust in mid-air |
| Start at frame 9, normal speed | on time | on time |

- **Change:** jump `start_frame` 0 to 9. Keep `play_rate` at 1.0.
- **Cost:** we lose the crouch. Keeping it would mean delaying the lift by 0.3 s after the press, which I don't recommend.

**3. The cob's hooves slide in the gallop, the main gait of the race.** The clip covers 5.6 m in 0.467 s, or 12 m/s, but the horse moves at 10.5 m/s. That is a slide of 0.7 m a loop, 12.5% of the stride. Our limit is 3%.

- **Change:** cob gallop rate 1.0 to 0.875 (10.5 ÷ 12). The slide becomes zero.

**4. The pony slides in every gait.** It is 0.8 of the cob's size, so its stride is 0.8 as long, but it moves at the same speed. On the cob's current rates it slides by 25% of its stride in the walk, trot and canter, and by 9.4% in the gallop.

- **Change:** give the pony its own rates, each the cob's corrected rate ÷ 0.8. The slide becomes zero.

| | Walk | Trot | Canter | Gallop |
|---|---|---|---|---|
| Cob | 1.0 | 1.25 | 1.0 | 0.875 |
| Fell pony | 1.25 | 1.5625 | 1.25 | 1.09375 |

**5. The trot plays one hoofbeat twice.** Frames 0 and 20 are the same pose, and both fire. Each loop gives three sounds and puffs where a trot has two.

- **Change in `clips.json`:** trot `hoof_events` from `[0, 10, 20]` to `[0, 10]`.

## What I would leave alone

- The cob's walk, trot and canter rates. They match the ground speed exactly.
- The hoof events in the walk, canter, gallop and jump. With the new start, the landing beats fall at 0.8 s and 0.9 s.
- The jump's 0.05 s blend and the 0.25 s blend between gaits.
- The 400 particle limit, which was measured on our slowest phone.
- The marker's size, its place in front of everything and its 180 s life. A typical race takes 95 s, but anyone still riding after 180 s would lose it.

## What must be watched in motion

- **Pony trot.** At 1.56 times it is past the 1.3 where we usually consider a new cycle, and it may look frantic. If so, choose between a pony trot clip and a slower pony trot. At 3.6 m/s it would play at 1.25.
- **Jump without the crouch**, from both canter and gallop, on both mounts. Check that it doesn't pop and still has weight.
- **Thinner dust.** Check that it still reads as a dry track, both with one rider and with eight.
- **Full race on the slowest phone.** Check that the marker stays visible from start to finish, especially in the crowded start and at the bends.
- **Gait changes.** Check for sliding or doubled hoof sounds during the 0.25 s blend.

## Decision for you

Are you happy to lose the crouch so the jump answers the button at once? I recommend yes, and the files are set that way.
