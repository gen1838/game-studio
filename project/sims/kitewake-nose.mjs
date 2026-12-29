// Kitewake: what holding "up" does, with a lid on the nose that depends on speed. By designer.
// The formulas of kitewake/flight/flight_model.gd, up and down only, plus a held turn. No device, no wind.
// Run: node project/sims/kitewake-nose.mjs
const PULL = 2.2, DRAG = 0.0019, G = 9.81, COST = 4, WEIGHT = 0.11, DT = 1 / 60, RAD = Math.PI / 180
const SPEEDS = [14, 16, 20, 34, 45], ANGLES = [-20, 0, 8.5, 45, 70]
const EASE = 35 // degrees a second, at most, that the lid lowers the nose
const SAG = { from: 14, to: 17, nose: -20, rate: 35 }

function lid(v) {
  if (v <= SPEEDS[0]) return ANGLES[0]
  for (let i = 1; i < SPEEDS.length; i++)
    if (v <= SPEEDS[i]) return ANGLES[i - 1] + (ANGLES[i] - ANGLES[i - 1]) * (v - SPEEDS[i - 1]) / (SPEEDS[i] - SPEEDS[i - 1])
  return ANGLES.at(-1)
}
function rate(v) {
  return v >= 30 ? 80 * 30 / v : 30 + 50 * Math.min(Math.max((v - 14) / 16, 0), 1)
}
function fly({ v = 34, p = 0, up = 1, turn = 0, seconds = 30, pull = PULL, old = false }) {
  let h = 0, sy = 0, sx = 0, stalled = false, stalls = 0, top = 0, low = Infinity, lowNose = 90, fastest = 0, drop = 0
  const at = {}
  for (let i = 1; i <= seconds * 60; i++) {
    const t = i * DT, before = p, k = 1 - Math.exp(-DT / WEIGHT)
    sy += (up - sy) * k; sx += (turn - sx) * k
    const was = stalled
    if (old) stalled = stalled ? v < 20 : v <= 14
    else stalled = stalled ? v < SAG.to : v < SAG.from
    if (stalled && !was) stalls++
    let work = 0, side = sx
    if (stalled) {
      if (old) { sy = 0; p = Math.max(p - 85 * DT, -60); side = 0 }
      else p = p > SAG.nose ? Math.max(p - SAG.rate * DT, SAG.nose) : p
    } else {
      const most = old ? 70 : lid(v)
      const wish = p + sy * rate(v) * DT
      const next = wish <= most ? wish : p > most ? Math.max(most, p - EASE * DT) : most
      // Only the turn that the hand makes costs speed, not the easing.
      work = Math.min(Math.max((next - p) / (rate(v) * DT), 0), 1); p = next
    }
    const v0 = v
    v = Math.max(v + (pull - DRAG * v * v - G * Math.sin(p * RAD) - COST * (work * work + side * side)) * DT, 1)
    h += (v0 + v) / 2 * Math.sin(p * RAD) * DT
    top = Math.max(top, h); drop = Math.max(drop, top - h); low = Math.min(low, v); lowNose = Math.min(lowNose, p)
    fastest = Math.max(fastest, (before - p) / DT)
    for (const s of [3, 5, 8, 12, 20, 30, 60]) if (Math.abs(t - s) < DT / 2) at[s] = Math.round(h)
  }
  return { height: at, 'end speed': +v.toFixed(1), 'end nose': +p.toFixed(1), 'least speed': +low.toFixed(1), 'lowest nose': +lowNose.toFixed(1), 'nose falls deg/s': Math.round(fastest), 'height lost': +drop.toFixed(1), stalls }
}
const show = (name, how) => console.log(name, JSON.stringify(fly(how)))
show('TODAY   up held from level   ', { old: true, seconds: 60 })
show('NEW     up held from level   ', { seconds: 60 })
show('NEW     half up from level   ', { up: 0.5, seconds: 60 })
show('NEW     up after a 100 m dive', { v: 52, p: -45, seconds: 60 })
show('NEW     up, slow start 20    ', { v: 20, seconds: 30 })
show('NEW     up and full turn     ', { turn: 1, seconds: 60 })
show('NEW     up and half turn     ', { turn: 0.5, seconds: 60 })
show('NEW     full turn, nose free ', { turn: 1, up: 0, seconds: 30 })
show('NEW     heavy load, up held  ', { pull: 1.4, v: 27, seconds: 60 })
for (const v of [13, 11, 9]) show(`NEW     sag from ${v} m/s, up held`, { v, seconds: 12 })
