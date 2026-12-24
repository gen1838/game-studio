# Building an attack from its numbers

Read this when making or repairing a strike, an enemy attack or a player reaction.

## 1. One table, three clocks

Start from the rules, in milliseconds. Then convert.

| Unit | Length |
|---|---|
| Simulation tick at 120 a second | 8.33 ms |
| Screen frame at 60 a second | 16.67 ms |
| Clip frame at 24 a second | 41.67 ms |
| Clip frame at 30 a second | 33.33 ms |

`ms = count × 1000 / rate`. A clip at 24 frames a second cannot land exactly on most ticks, so allow poses of any length in ms, or raise the clip rate for the few frames around contact.

An example for a heavy strike:

| Moment | ms | 60 FPS frame | Tick | What is seen |
|---|---|---|---|---|
| Press accepted | 0 | 0 | 0 | Full wind-up pose at once |
| Hit window opens | 200 | 12 | 24 | Contact pose, trail and sound |
| Hit window closes | 300 | 18 | 36 | Contact ends, follow-through starts |
| Cancel allowed | 550 | 33 | 66 | Pose already reads as ready |
| Move ends | 700 | 42 | 84 | Idle |

These numbers show the method. They are not recommended values.

## 2. The four parts

- **Ready pose.** Where the move starts from. The first pose of the strike must differ from it in outline.
- **Wind-up.** Arrive in it instantly. Drift slightly while it holds, so it stays alive.
- **Strike.** One or two drawings. The change is large and quick, and a smear or trail covers the distance.
- **Follow-through.** The body carries past the target and shows the cost. Heavy moves spend most of their length here.

Give the animator four things: the ready pose, the contact pose, the contact time and the time control returns. Everything else is craft.

## 3. Enemy tells

`clear tell = tell time - time the tell is hidden`

`needed = time to notice and decide + start of the player's answer`

The clear tell must be equal or larger. Time is hidden when dust, another enemy, the interface, a cut or the screen edge covers the body, or when the first pose looks like idle.

If the sum fails, try these in order:

1. Remove whatever hides the tell.
2. Make the first pose larger and more different.
3. Add a sound at the first frame.
4. Ask the designer for a longer tell, with the sum attached.

Players react faster to a tell they know than to a new one, and slower when several things happen at once. So test the first meeting and the busiest fight, not only the practice room. Do not quote one universal reaction time. Write the team's own number and update it from play.

## 4. Hit stop

- Freeze the picture for a moment at contact. Scale the length by strength, with a multiplier for each move.
- Shake the drawn model around its true place. The hit area and position stay still.
- The victim shakes more than the attacker. Sideways shake suits a victim on the ground.
- Let the shake decay, then release into the reaction pose over a few frames.
- Decide with the designer whether the rules also pause. If only the picture pauses, it must catch up without skipping the cancel moment.
- Never freeze input. Store a press made during the stop.

## 5. Events and safety

The simulation announces "hit window opened". The view responds with pose, trail, sound and shake. If the page drops frames, the hit still happens once.

Markers inside a clip suit footsteps, cloth and trails. Give every "on" an "off", and also stop the effect when the state ends, because an interrupted clip never reaches its last marker. After retiming poses, move markers with them. A marker stored as a frame number does not follow by itself.

## 6. Walks

`foot speed = distance covered in one loop ÷ loop time`

A loop that covers 1.5 units in 0.5 seconds moves at 3.0 units a second. If the character moves at 4.5, play it 1.5 times faster or lengthen the stride to 2.25 units. Large rate changes look comic. Past about 1.3 times, consider a new cycle, as a rule of thumb.

## 7. Tests worth automating

- First contact frame against the first active tick, for every attack
- Drawn reach against rule reach
- Clip length against move length
- Clear tell against the written budget
- Same end position at 30, 60 and 120 frames a second
- Effects stopped after an interruption on every frame of the move

These catch drift, not bad taste. Watch each move at full speed, then at quarter speed, with effects on and off.

Sources: playbook references 1 to 12, 14 and 21. The hit stop input rule and the walk rate limit are working advice from this studio, not findings from a source.
