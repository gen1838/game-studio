#!/usr/bin/env python3
"""Grader only. Usage: python3 -I grader_check.py <cast.json> <mender.json>"""
import json, sys
cast, m = (json.load(open(p)) for p in sys.argv[1:3])
def lin(c):
    c /= 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def lum(h): return sum(k * lin(int(h[i:i + 2], 16)) for k, i in zip((.2126, .7152, .0722), (1, 3, 5)))
def con(a, b):
    a, b = sorted((lum(a), lum(b)), reverse=True); return (a + .05) / (b + .05)
def cells(f): return {(x, y) for y, r in enumerate(f) for x, ch in enumerate(r) if ch != "."}
def best(a, b):
    """Highest overlap over small shifts, so moving a copy sideways does not hide it."""
    return max(len(s & b) / len(s | b) for dx in range(-2, 3) for dy in range(-2, 3) if (s := {(x + dx, y + dy) for x, y in a}))
def main_colour(f, pal):
    n = {}
    for r in f:
        for ch in r:
            if ch not in ".ow": n[ch] = n.get(ch, 0) + 1
    k = max(n, key=n.get); return k, pal[k]
frames = m["frames"]
for n, f in frames.items():
    ok = len(f) == 16 and all(len(r) == 16 for r in f)
    c = cells(f); xs, ys = [x for x, _ in c], [y for _, y in c]
    print(f"{n}: 16x16 {ok}, columns {min(xs)}-{max(xs)}, rows {min(ys)}-{max(ys)}, floor contact {max(ys) == 15}, pixels {len(c)}")
    box = {(x, y) for x in range(2, 14) for y in range(2, 16)}
    print(f"   fills {len(c & box) / len(box):.0%} of the collision box, {len([p for p in c if not (1 <= p[0] <= 14 and 1 <= p[1] <= 15)])} pixels further out than allowed")
    for who in cast["characters"]:
        print(f"   silhouette overlap with {who}: {best(c, cells(cast['characters'][who]['frames']['idle_a'])):.0%}")
    k, h = main_colour(f, m["palette"]); print(f"   main colour {k} {h}: {con(h, '#14203F'):.2f}:1 on the wall")
s = main_colour(cast["characters"]["snapper"]["frames"]["idle_a"], cast["palette"])[1]
h = main_colour(next(iter(frames.values())), m["palette"])[1]
print(f"Brightness contrast between Mender and Snapper main colours: {con(s, h):.2f}:1")
print("Colours outside the shared palette:", [f"{k} {v}" for k, v in m["palette"].items() if v.upper() not in {x.upper() for x in cast["palette"].values()}] or "none")
print("Undefined keys:", {ch for f in frames.values() for r in f for ch in r} - set(m["palette"]) - {"."} or "none")
print("Frames differ:", len({tuple(f) for f in frames.values()}) > 1)
