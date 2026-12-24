# Signal Keeper: interface notes, build 0.6

A keeper climbs a lighthouse at night. The **flare** burns away the dark, then has to recharge. Players must know when it is ready, because it is the only defense.

- Inputs: keyboard, gamepad (standard layout), touch.
- Smallest supported screens: 360x640 and 640x360 CSS pixels.
- The simulation runs at 120 ticks a second. While paused, no ticks run. `sim.flare.cooldownTicks` counts down to 0. At 0 the flare can fire.
- Events: `flare_fired`, `flare_refused`, `flare_ready` (sent on the tick that the cooldown reaches 0), `phase_changed`.
- Readiness is shown three ways: icon color, a text label and a chime.
- On touch, every menu has a close button (`#close`) at the top right that goes back one screen, beside `#mute`.
- In menus, sliders change with left and right. Up and down move the focus. `null` means nothing happens.
- Design has signed off the look: green for ready, red for recharging, white menu panels.
