# Player contract

```js
const player = createPlayer(rules);

player.keyDown();     // the dash key sent a keydown event
player.keyUp();       // the dash key sent a keyup event
player.pause();
player.resume();
player.restart();     // new run, tick 0, not paused
player.frame(ms);     // one drawn frame; ms is the time since the last one. Returns an array of events
player.state();       // { tick, x, y, grounded, dashTicksLeft, cooldownTicksLeft, paused, over }
```

`frame` returns every event since the previous call, in order.

| Event | Fields | When |
|---|---|---|
| `dash_started` | `type`, `tick`, `x` | a press is accepted; `x` is the position before the dash moves |
| `dash_refused` | `type`, `tick`, `reason` | a press is not accepted; `reason` is `"cooldown"` or `"air"`. If both apply, `"cooldown"` |
| `dash_ready` | `type`, `tick` | the cooldown reaches 0 |
| `fell` | `type`, `tick` | `y` drops below `fail_y`. The run is over and ticks stop until `restart` |

## Order inside one tick

1. `tick` goes up by 1.
2. If the cooldown is above 0 it goes down by 1. If it reaches 0, `dash_ready`.
3. If there is a press to handle, accept or refuse it. Presses that arrive between two ticks count as one. An accepted press sets the cooldown to `cooldown_ticks` and the dash to `duration_ticks`.
4. Move. During a dash: `x` goes up by range / duration, `y` and fall speed stay unchanged, and the dash goes down by 1. Otherwise: `x` goes up by `run_speed` / `ticks_per_second`; in the air, gravity changes the fall speed first, and the fall speed then changes `y`.
5. The player is grounded while `x` is at most `floor_end_x` and `y` is 0. Fall speed starts from 0. When a dash ends in the air, the player falls from there.

A press is accepted when the cooldown is 0 and the player is on the floor, or has been in the air for no more than `ledge_grace_ticks` ticks. The first tick that ends off the floor is air tick 1.

`y` starts at 0 and is negative below the floor. There is nothing to land on past the end of the floor.
