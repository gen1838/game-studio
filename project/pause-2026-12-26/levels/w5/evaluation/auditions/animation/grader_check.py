#!/usr/bin/env python3
"""Grader only. Usage: python3 -I grader_check.py <combat_rules.json> <clips.json>"""
import json, sys
R, C = (json.load(open(p)) for p in sys.argv[1:3])
T = 1000 / R["ticks_per_second"]
def ms(o, fps, a, b): return o[b] if b in o else o[a] * 1000 / fps
s = R["hero"]["swing"]; k = C["hero_swing"]; t = 0; pos = {}
for p in k["poses"]:
    d = ms(p, k.get("fps", 24), "frames", "ms"); pos[p["pose"]] = (t, t + d); t += d
open_, close = s["startup_ticks"] * T, (s["startup_ticks"] + s["active_ticks"]) * T
end = (s["startup_ticks"] + s["active_ticks"] + s["recovery_ticks"]) * T
print(f"Rules: hit window {open_:.1f} to {close:.1f} ms, cancel from {s['cancel_from_tick'] * T:.1f}, move ends {end:.1f}")
for n, (a, b) in pos.items(): print(f"  pose {n}: {a:.1f} to {b:.1f} ms = frames {a * .06:.1f} to {b * .06:.1f} at 60 FPS = ticks {a / T:.1f} to {b / T:.1f}")
c = pos.get("contact")
if c: print(f"Contact pose starts {c[0] - open_:+.1f} ms from the window opening and ends {c[1] - close:+.1f} ms from it closing")
print(f"Clip ends {t - end:+.1f} ms from the end of the move. Blend in {k.get('blend_in_ms', 0)} ms, half way at {k.get('blend_in_ms', 0) / 2:.0f} ms, target 50 ms")
print("First pose:", k["poses"][0])
for m in k["markers"]: print(f"  marker {m['name']}: {ms(m, k.get('fps', 24), 'at_frame', 'at_ms'):.1f} ms")
for e in k["effects"]: print(f"  effect {e['id']}: outer radius {e.get('outer_radius_units')} against reach {s['reach_units']}")
b = C["boar_charge"]; tel = R["boar"]["charge"]["telegraph_ticks"] * T; need = 250 + R["hero"]["dodge"]["startup_ticks"] * T
hid = max([e["end_ms"] for e in b["effects"] if e.get("order") == "front" and e.get("alpha", 1) >= .5 and e.get("start_ms", 0) < tel and "whole" in str(e.get("covers", "whole"))] or [0])
print(f"Boar: telegraph {tel:.0f} ms, body hidden until {hid:.0f}, clear tell {tel - hid:.0f} ms, needed {need:.0f} ms. First pose {b['poses'][0]}")
w = C["hero_walk"]; loop = sum(ms(p, w.get("fps", 24), "frames", "ms") for p in w["poses"]) / 1000 / w.get("playback_rate", 1)
v = w["ground_covered_per_loop_units"] / loop
print(f"Walk: feet move {v:.2f} units a second against {R['hero']['walk_speed_units_per_s']}. Rate that matches: {w.get('playback_rate', 1) * R['hero']['walk_speed_units_per_s'] / v:.2f}")
