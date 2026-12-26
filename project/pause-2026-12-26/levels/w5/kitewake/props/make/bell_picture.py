"""Paints bell.png, the bronze of Halfloaf's great bell: flat patches with firm edges, green where water runs, bright where the hammer strikes. By props.
Run: python3 bell_picture.py (needs PIL). Across: once round the bell, 0 = the hammer's side, 3/4 = the front. Down: from the shoulder to the lip, 5.1 m."""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter

K, W, H = 2, 2048, 768                                  # painted at twice the size
M = H / 5.1                                            # points to a metre, down
ACROSS = W / (math.tau * 2.0)                          # and across, where the bell is 2 m in radius
BASE, DARK, DEEP, LIGHT, GREEN, GREEN_L, BRIGHT, LINE = "#967a43", "#7f6839", "#685632", "#ad8f50", "#5f7d62", "#7a9a78", "#d6b05a", "#4a3d26"
BANDS = ((.80, 1.36), (3.62, 4.14))                    # metres under the shoulder

r = random.Random(12)
im = Image.new("RGB", (W * K, H * K), BASE)
d = ImageDraw.Draw(im)
X, Y = lambda u: u * W * K, lambda z: z * M * K


def blob(u, z, wide, high, colour, n=15, rough=.22):
    """An uneven patch; drawn three times, so that it goes on across the seam of the picture."""
    q = []
    for i in range(n):
        a, k = math.tau * i / n, 1 + r.uniform(-rough, rough)
        q.append((X(u) + math.cos(a) * wide * ACROSS * K * k, Y(z) + math.sin(a) * high * M * K * k))
    for s in (-1, 0, 1):
        d.polygon([(x + s * W * K, y) for x, y in q], fill=colour)


def run(u, z, wide, long, colour):
    """Where water ran down: tongues side by side, each its own length, broad at the top and round at the end."""
    n = max(2, round(wide / .17))
    for i in range(n):
        x = X(u) + ((i + .5) / n - .5 + r.uniform(-.06, .06)) * wide * ACROSS * K
        w = wide / n * ACROSS * K * r.uniform(.55, .85)
        middle = 1 - abs((i + .5) / n * 2 - 1) * .55
        end = z + long * middle * r.uniform(.55, 1)
        left, right = [], []
        for k in range(9):
            q = k / 8
            h, v = Y(z + (end - z) * q), w * (1 - .55 * q) * (1 if k < 8 else .45)
            sway = math.sin(q * 5 + i) * w * .10
            left.append((x - v + sway, h))
            right.append((x + v * r.uniform(.85, 1.1) + sway, h))
        for s in (-1, 0, 1):
            d.polygon([(p + s * W * K, h) for p, h in left + right[::-1]], fill=colour)


for i in range(15):
    blob((i + r.uniform(-.3, .3)) / 15, r.uniform(1.5, 3.5), r.uniform(.5, .95), r.uniform(.4, .8), DARK if i % 2 else LIGHT)
for i in range(8):
    blob((i + r.uniform(-.3, .3)) / 8, r.uniform(1.7, 3.3), r.uniform(.2, .4), r.uniform(.3, .55), DEEP if i % 2 else BASE)
for i in range(11):
    blob((i + r.uniform(-.3, .3)) / 11, r.uniform(4.3, 5.0), r.uniform(.4, .8), r.uniform(.12, .25), DARK if i % 2 else LIGHT)
for i in range(7):
    blob((i + r.uniform(-.3, .3)) / 7, r.uniform(.1, .6), r.uniform(.5, .9), r.uniform(.12, .22), DARK if i % 2 else LIGHT)
for u, wide, long in ((.69, .75, 1.7), (.80, .40, 1.1), (.56, .60, 1.5), (.40, .80, 1.8), (.27, .45, 1.0), (.90, .35, .9), (.15, .55, 1.3)):
    run(u, BANDS[0][1], wide, long, GREEN)
    run(u + .004, BANDS[0][1], wide * .42, long * .72, GREEN_L)
for u, wide, long in ((.66, .8, .62), (.77, .45, .42), (.50, .7, .55), (.34, .6, .60), (.20, .5, .40), (.86, .5, .5)):
    run(u, BANDS[1][1], wide, long, GREEN)
    run(u - .004, BANDS[1][1], wide * .4, long * .66, GREEN_L)
for u in (0,):                                         # the hammer's place, worn bright
    blob(u, 4.62, .95, .42, LIGHT, 17, .16)
    blob(u, 4.66, .62, .30, BRIGHT, 15, .16)
for a, b in BANDS:                                     # two calm bands: rings side by side, nothing smaller
    d.rectangle([0, Y(a), W * K, Y(b)], fill=LIGHT)
    n = 24
    for i in range(n):
        x, y, q = X((i + .5) / n), Y((a + b) / 2), (b - a) * .33 * M * K
        w = q * (1 / .92) * (1.0 if a < 2 else 1.0)
        d.ellipse([x - w, y - q, x + w, y + q], fill=DARK, outline=LINE, width=4)
        d.ellipse([x - w * .45, y - q * .45, x + w * .45, y + q * .45], fill=LIGHT, outline=LINE, width=3)
    for z in (a, b):
        d.rectangle([0, Y(z) - 5, W * K, Y(z) + 5], fill=LINE)
        d.rectangle([0, Y(z) + (9 if z == a else -21), W * K, Y(z) + (21 if z == a else -9)], fill=BRIGHT if z == a else DARK)
s = X(.79)                                             # the seam of the mould
d.rectangle([s - 5, 0, s + 5, H * K], fill=DEEP)
d.rectangle([s + 6, 0, s + 13, H * K], fill=LIGHT)
im.resize((W, H), Image.LANCZOS).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "bell.png"), optimize=True)
