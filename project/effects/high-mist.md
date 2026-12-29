# Mist below the high cloud

By `effects`, 2026-12-29, for flight 26. **Message:** the ceiling is close.

Picture `high-mist.png`: the kite 25, 15, 10 and 6 m below it; then 10 and 6 m with less motion.

**Files:** `kitewake/look/effects/high_mist.gd`, `high_mist.gdshader`.

## What it shows

Swathes of mist begin 15 m below the underside and get thicker upwards, until the white itself takes over. They stand in the real air: their own height decides how thick they are, not the camera's. So they also tell how near it is while the cloud stands still. White and grey like cloud, broad and soft, never like the slate strokes of sinking air.

There is no sign for "it is sinking" from me. Two tries failed by eye: torn fringes looked like square flags, soft swellings had hard upper edges in rows. The cloud's own movement and the mist must carry it.

## Hook, for environment B

```gdscript
var signs := HighMistLook.new()   # in the tree from the start of the flight
add_child(signs)
signs.follow(under())             # every frame
```

One draw, none while you are more than 35 m below.

## Checks

| Check | Result |
|---|---|
| 25, 15, 10, 6 m below, cloud standing still, by day | PASS by eye, private copy |
| Less motion, 10 and 6 m | PASS by eye |
| Beside the cloud's own steps while it sinks round you | NOT_RUN: in the film it stayed 35 m above |
| Evening and night | NOT_RUN |
| In flight 26 with its own light | NOT_RUN |
| Full run, "no new way of drawing in flight" | NOT_RUN |
| Frame time on a player's computer | NOT_RUN |
