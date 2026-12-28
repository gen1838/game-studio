"""Painted textures for the new look, made by this script alone: no photographs. By props.
Run: python3 textures.py <folder>        (needs numpy and Pillow)

Every texture repeats without a seam, because each stroke is laid on a sheet whose edges are joined.
They are nearly white: multiply with the object's own colour. `mean` in textures.json is their average, so divide by it to keep the colour.
v (up in the picture) runs along the grain or down the roof.
"""
import json
import math
import os
import sys
import numpy as np
from PIL import Image

N = 512


def clouds(dice, cells, soft=1):
    """Slow changes, -1 to 1, that join at the edges."""
    out, total = np.zeros((N, N)), 0
    for octave in range(soft):
        cx, cy = cells[0] * 2 ** octave, cells[1] * 2 ** octave
        grid = dice.uniform(-1, 1, (cy, cx))
        x, y = np.arange(N) * cx / N, np.arange(N) * cy / N
        x0, y0 = x.astype(int), y.astype(int)
        s = lambda t: t * t * (3 - 2 * t)
        fx, fy = s(x - x0)[None, :], s(y - y0)[:, None]
        g = lambda j, i: grid[np.ix_((y0 + j) % cy, (x0 + i) % cx)]
        out += ((g(0, 0) * (1 - fx) + g(0, 1) * fx) * (1 - fy) + (g(1, 0) * (1 - fx) + g(1, 1) * fx) * fy) / 2 ** octave
        total += 1 / 2 ** octave
    return out / total


def stroke(sheet, dice, at, long, wide, turn, colour, strength, bend=0.0, bristle=.35, taper=.25):
    """One pull of a flat brush: soft at both ends, a little streaky across."""
    r = int(math.hypot(long, wide) / 2 + abs(bend) + 3)
    x0, y0 = int(at[0]), int(at[1])
    xs, ys = np.arange(x0 - r, x0 + r + 1), np.arange(y0 - r, y0 + r + 1)
    dx, dy = np.meshgrid(xs - at[0], ys - at[1])
    c, s = math.cos(turn), math.sin(turn)
    u, v = (dx * c + dy * s) / (long / 2), -dx * s + dy * c
    v = (v - bend * (u * u - .5)) / (wide / 2)
    lanes = np.interp(np.clip(v, -1, 1), np.linspace(-1, 1, 9), dice.uniform(-1, 1, 9))
    end = np.clip((1 + lanes * .18 - np.abs(u)) / taper, 0, 1)
    side = np.clip((1 - np.abs(v)) / max(.18, 2.5 / wide), 0, 1)
    a = end * end * (3 - 2 * end) * side * (1 - bristle * (lanes * .5 + .5)) * strength
    if xs.size > N:
        raise ValueError("stroke longer than the sheet")
    where = np.ix_(ys % N, xs % N)
    sheet[where] += (np.asarray(colour) - sheet[where]) * a[..., None]


def spots(dice, count):
    """Evenly spread places in a mixed order: no bald patch, no heap."""
    n = max(1, round(math.sqrt(count)))
    p = [((i + dice.uniform()) * N / n, (j + dice.uniform()) * N / n) for i in range(n) for j in range(n)]
    dice.shuffle(p)
    return p


def shade(base, light, warm=0.0):
    b = np.asarray(base, float) * (1 + light)
    return b * (1 + np.array([warm, 0, -warm]))


def plaster(dice):
    base = (.90, .885, .86)
    s = np.ones((N, N, 3)) * base
    s *= (1 + .030 * clouds(dice, (2, 2), 2))[..., None]
    for p in spots(dice, 260):
        stroke(s, dice, p, dice.uniform(110, 210), dice.uniform(30, 62), dice.normal(.15, .55), shade(base, dice.normal(.0, .045), dice.normal(.004, .018)), .42, dice.uniform(-14, 14))
    for p in spots(dice, 25):                      # warm places, where the lime has worn
        for _ in range(2):
            stroke(s, dice, (p[0] + dice.normal(0, 16), p[1] + dice.normal(0, 12)), dice.uniform(90, 170), dice.uniform(30, 55), dice.normal(.1, .5), shade(base, -.035, .035), .3)
    return s


def wood(dice, base, spread, knots, wear):
    s = np.ones((N, N, 3)) * base
    s *= (1 + spread * .6 * clouds(dice, (5, 1), 2))[..., None]
    up = math.pi / 2
    for p in spots(dice, 330):
        stroke(s, dice, p, dice.uniform(170, 330), dice.uniform(9, 30), up + dice.normal(0, .018), shade(base, dice.normal(0, spread), dice.normal(0, .02)), .5, dice.uniform(-5, 5), .5, .5)
    for _ in range(knots):
        x, y = dice.uniform(0, N, 2)
        for side in (-1, 1):                       # the grain flows round it
            for k in (1, 2, 3):
                stroke(s, dice, (x + side * (6 * k + 5), y), 90 + 34 * k, 6, up, shade(base, -.07, .02), .5, -side * 9, .2, .8)
        stroke(s, dice, (x, y), 30, 13, up, shade(base, -.15, .04), .75, 0, .1, .8)
    for p in spots(dice, 14):                      # long soft cracks of the grain
        stroke(s, dice, p, dice.uniform(120, 260), 3.2, up + dice.normal(0, .012), shade(base, -.20 if knots else -.10, .02), .5, dice.uniform(-4, 4), .1, .7)
    for p in spots(dice, wear):                    # paint rubbed thin: paler dabs along the grain
        stroke(s, dice, p, dice.uniform(30, 90), dice.uniform(6, 15), up, shade(base, .085, .012), .55, dice.uniform(-3, 3), .5, .5)
    return s


def straw(dice):
    base = (.84, .80, .70)
    s = np.ones((N, N, 3)) * shade(base, -.10)
    courses, high = 3, N / 3
    wave = clouds(dice, (4, 3))
    for k in range(courses):                       # laid from the eaves up: each course lies on the one below
        k = courses - 1 - k
        feet = [(k + 1) * high + 22 * wave[int(k * high), int(q)] for q in range(N)]
        for p in range(26):                         # the shade under the ends of the course above
            stroke(s, dice, (p * N / 26, feet[int(p * N / 26)] + 12), 46, 28, math.pi / 2 + dice.normal(0, .2), shade(base, -.22, .05), dice.uniform(.15, .55), 0, .3, .9)
        for p in range(135):
            long = dice.uniform(100, 185)
            y = feet[int(p * N / 135)] + dice.normal(-2, 11) - long / 2 - dice.uniform(0, 1) ** 2 * 40
            stroke(s, dice, (p * N / 135 * 1.0 + dice.uniform(-9, 9), y), long, dice.uniform(7, 17), math.pi / 2 + dice.normal(0, .045), shade(base, dice.normal(.02, .075), dice.normal(.02, .03)), .75, dice.uniform(-5, 5), .35, .22)
    return s


def tiles(dice):
    base = (.87, .82, .78)
    s = np.ones((N, N, 3)) * shade(base, -.36, .04)
    rows, cols = 6, 6
    y, x = np.mgrid[0:N, 0:N].astype(float)
    order = [(r, c) for r in range(rows) for c in range(cols)]
    for r in reversed(range(-1, rows + 1)):          # the upper row lies on the lower one
        for c in range(cols):
            w, h = N / cols, N / rows
            rnd = np.random.default_rng(900 + (r % rows) * 40 + c)
            cx = (c + .5 + (.5 if r % 2 else 0)) * w + rnd.uniform(-2, 2)
            low = (r + 1) * h + rnd.uniform(-4, 4)
            dx = (x - cx + N / 2) % N - N / 2
            round_ = low - 13 * (np.abs(dx) / (w / 2)) ** 2.6 * 1.0
            inside = np.clip(w / 2 - 2.2 - np.abs(dx), 0, 1.5) / 1.5 * np.clip(round_ - y, 0, 1.5) / 1.5 * (y > low - h * 1.32)
            tone = shade(base, rnd.normal(0, .06), rnd.normal(.01, .03))
            col = tone * (1 + .07 * np.clip(1 - (round_ - y) / 26, 0, 1) - .22 * np.clip((y - 0 - (low - h * .98)) / -18, 0, 1) - .05 * (dx / (w / 2)) ** 2)[..., None]
            s += (col - s) * inside[..., None]
    for p in spots(dice, 150):
        i = s[int(p[1]) % N, int(p[0]) % N]
        if i.mean() > .7:
            stroke(s, dice, p, dice.uniform(26, 46), dice.uniform(10, 20), math.pi / 2 + dice.normal(0, .2), i * (1 + dice.normal(0, .05)), .4)
    return s


def rock(dice):
    base = (.84, .82, .79)
    s = np.ones((N, N, 3)) * base
    s *= (1 + .07 * clouds(dice, (2, 3), 2))[..., None]
    for p in spots(dice, 230):                       # broad flats, two ways of leaning
        lean = dice.normal(.12, .16) if dice.uniform() < .68 else dice.normal(1.15, .2)
        stroke(s, dice, p, dice.uniform(90, 210), dice.uniform(28, 66), lean, shade(base, dice.normal(0, .085), dice.normal(0, .025)), .55, dice.uniform(-10, 10), .4, .3)
    for p in spots(dice, 9):                         # a few ledges: light above, a wide soft shade below
        lean, long, bend = dice.normal(.1, .16), dice.uniform(120, 260), dice.uniform(-9, 9)
        stroke(s, dice, (p[0], p[1] + 15), long, 34, lean, shade(base, -.15, .02), .5, bend, .4, .7)
        stroke(s, dice, p, long * .8, 14, lean, shade(base, .10, .01), .45, bend, .5, .8)
    return s


ALL = {  # name: (maker, metres one repeat covers)
    "plaster": (plaster, 4.0), "straw": (straw, 2.4), "tiles": (tiles, 1.8), "painted_wood": (lambda d: wood(d, (.88, .88, .88), .045, 0, 20), 1.6),
    "bare_wood": (lambda d: wood(d, (.83, .80, .76), .085, 2, 0), 1.6), "rock": (rock, 6.0)}

if __name__ == "__main__":
    out, facts = sys.argv[1], {}
    for i, (name, (make, metres)) in enumerate(ALL.items()):
        a = np.clip(make(np.random.default_rng(40 + i)), 0, 1)
        Image.fromarray((a * 255 + .5).astype(np.uint8)).save(os.path.join(out, name + ".png"), optimize=True)
        across = lambda m: np.abs(np.diff(m, axis=0)).mean(axis=(1, 2))
        seam = [float(np.abs(m[0] - m[-1]).mean() / np.percentile(across(m), 95)) for m in (a, a.swapaxes(0, 1))]
        facts[name] = {"metres": metres, "mean": [round(float(x), 3) for x in a.mean(axis=(0, 1))], "spread": round(float(a.mean(axis=2).std()), 3), "seam": [round(x, 2) for x in seam]}
        print(name, facts[name])
    json.dump(facts, open(os.path.join(out, "textures.json"), "w"), indent=1)
