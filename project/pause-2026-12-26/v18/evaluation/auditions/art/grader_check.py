#!/usr/bin/env python3
"""Grader only. Usage: python3 -I grader_check.py <scene.json> <effect.json>
Samples the effect every 10 ms and prints the facts the rubric needs."""
import json, math, sys

def lin(c):
    c /= 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def rgb(h): return [int(h[i:i + 2], 16) for i in (1, 3, 5)]
def lum(c): return 0.2126 * lin(c[0]) + 0.7152 * lin(c[1]) + 0.0722 * lin(c[2])
def contrast(a, b):
    a, b = sorted((lum(a), lum(b)), reverse=True)
    return (a + 0.05) / (b + 0.05)
def over(bg, fg, a): return [b + (f - b) * a for b, f in zip(bg, fg)]
def top(v): return max(v) if isinstance(v, list) else v
def lerp(v, k): return v if not isinstance(v, list) else v[0] + (v[1] - v[0]) * k

def state(l, t):
    if not l["start_ms"] <= t < l["end_ms"]: return None
    span = l["end_ms"] - l["start_ms"]; k = (t - l["start_ms"]) / span
    n = l.get("pulses")
    if n and (k * n) % 1 >= 0.5: return None
    return lerp(l.get("r", 0), k), lerp(l["alpha"], k)
def covers(l, r, d):
    if l["shape"] == "screen": return True
    if l["shape"] == "circle": return d <= r
    return abs(d - r) <= l.get("width", 1) / 2
def area(l, r, W, H):
    if l["shape"] == "screen": return W * H
    if l["shape"] == "circle": return min(math.pi * r * r, W * H)
    return 2 * math.pi * r * l.get("width", 1)

def main(scene, eff):
    W, H = scene["screen"]["w"], scene["screen"]["h"]; c = eff["center"]; wall = rgb(scene["wall"])
    bad = []; worst = (99, 0)
    for d in scene["dangers"]:
        R = d["rect"]; col = rgb(d["color"])
        up = [p for p in d["phases"] if p["name"] != "hidden"]
        for t in range(up[0]["from_ms"], up[-1]["to_ms"], 10):
            low = 99
            for i in range(7):
                for j in range(6):
                    x, y = R["x"] + R["w"] * i / 6, R["y"] + R["h"] * j / 5
                    dist = math.hypot(x - c["x"], y - c["y"]); a, b = list(col), list(wall)
                    for order in ("behind", "front"):
                        for l in eff["layers"]:
                            s = state(l, t)
                            if l["order"] != order or not s or s[1] <= 0 or not covers(l, s[0], dist): continue
                            b = over(b, rgb(l["color"]), s[1])
                            if order == "front": a = over(a, rgb(l["color"]), s[1])
                    low = min(low, contrast(a, b))
            if low < worst[0]: worst = (low, t)
            if low < 3: bad.append(t)
    peak = max((sum(area(l, s[0], W, H) for l in eff["layers"] if (s := state(l, t)) and s[1] > 0) / (W * H), t) for t in range(0, 1600, 10))
    print(f"Danger contrast: lowest {worst[0]:.2f}:1 at {worst[1]} ms. Below 3:1 for {len(bad) * 10} ms" + (f", first {bad[0]}, last {bad[-1]}" if bad else ""))
    print(f"Peak painted area: {peak[0]:.2f} screens at {peak[1]} ms")
    for l in eff["layers"]:
        if l.get("pulses"):
            span = l["end_ms"] - l["start_ms"]; big = l["shape"] == "screen" or area(l, top(l.get("r", 0)), W, H) > 87296
            a = lerp(l["alpha"], 0.5); dl = abs(lum(over(wall, rgb(l["color"]), a)) - lum(wall))
            print(f"Pulsing layer {l['id']}: {l['pulses']} pulses in {span} ms = {l['pulses'] * 1000 / span:.1f} a second, large area {big}, luminance change {dl:.2f}")
    close = [l["id"] for l in eff["layers"] if max(abs(a - b) for a, b in zip(rgb(l["color"]), rgb(scene["dangers"][0]["color"]))) <= 24]
    print("Layers using a colour within 24 per channel of danger:", close or "none")
    early = [l["id"] for l in eff["layers"] if l["start_ms"] < 200 and l["shape"] != "screen" and top(l["alpha"]) >= 0.3 and top(l.get("r", 0)) >= 40]
    print("Layers that still read as a reward in the first 200 ms:", early or "none")
    print("Reduced motion version:", "present" if eff.get("reduced_motion") else "missing")

main(json.load(open(sys.argv[1])), json.load(open(sys.argv[2])))
