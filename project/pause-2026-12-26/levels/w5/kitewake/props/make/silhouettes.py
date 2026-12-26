"""The sheet of silhouettes for the owner: machines whose look is not decided yet, three each. By props.
Run: python3 silhouettes.py <out.png>. Metres; every picture has a person of 1.70 m in it."""
import math
import sys
from PIL import Image, ImageDraw, ImageFont

BACK, INK, PIPE, SOFT = "#eef1f3", "#33373b", "#5f8f7c", "#8b949b"
W, H, SS = 620, 400, 3


def font(size):
    for name in ("DejaVuSans.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default(size)


class Sheet:
    def __init__(self, metres_high, middle=0.0):
        self.im = Image.new("RGB", (W * SS, H * SS), BACK)
        self.d = ImageDraw.Draw(self.im)
        self.k = (H - 80) * SS / metres_high
        self.mid = middle
        self.d.rectangle([0, (H - 34) * SS, W * SS, H * SS], fill="#dbe0e3")

    def p(self, x, y):
        return ((x - self.mid) * self.k + W * SS / 2, (H - 34) * SS - y * self.k)

    def poly(self, pts, c=INK):
        self.d.polygon([self.p(*q) for q in pts], fill=c)

    def box(self, x0, y0, x1, y1, c=INK):
        self.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c)

    def line(self, pts, w, c=INK):
        for a, b in zip(pts, pts[1:]):
            n = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
            dx, dy = -(b[1] - a[1]) / n * w / 2, (b[0] - a[0]) / n * w / 2
            self.poly([(a[0] + dx, a[1] + dy), (b[0] + dx, b[1] + dy), (b[0] - dx, b[1] - dy), (a[0] - dx, a[1] - dy)], c)
        for q in pts[1:-1]:
            self.disc(*q, w / 2, c)

    def disc(self, x, y, r, c=INK):
        a, b = self.p(x, y), r * self.k
        self.d.ellipse([a[0] - b, a[1] - b, a[0] + b, a[1] + b], fill=c)

    def wheel(self, x, y, r, spokes=8, teeth=0, rim=.16, turn=.2):
        for i in range(teeth):
            a = math.tau * i / teeth
            t, w = (math.cos(a), math.sin(a)), math.tau * r / teeth * .24
            self.poly([(x + t[0] * r * .95 - t[1] * w * s, y + t[1] * r * .95 + t[0] * w * s) for s in (-1, 1)] + [(x + t[0] * r * 1.09 - t[1] * w * .6 * s, y + t[1] * r * 1.09 + t[0] * w * .6 * s) for s in (1, -1)])
        self.disc(x, y, r)
        self.disc(x, y, r * (1 - rim), BACK)
        for i in range(spokes):
            a = turn + math.tau * i / spokes
            self.line([(x, y), (x + math.cos(a) * r * .92, y + math.sin(a) * r * .92)], r * .09)
        self.disc(x, y, r * .2)

    def person(self, x):
        self.box(x - .16, 0, x + .16, .85)
        self.box(x - .24, .75, x + .24, 1.42)
        self.disc(x, 1.56, .15)

    def drum(self, x, y):
        self.box(x - .7, y + .15, x + .7, y + 1.5); self.disc(x, y + 1.45, .68); self.box(x - .15, y + 1.5, x + .15, y + 2.2)

    def drums(self, x, tiers, n=3):
        for t in range(tiers):
            for i in range(n):
                self.drum(x + i * 2, t * 3.1)
            if t:
                self.box(x - 1, t * 3.1 - .4, x + n * 2 - 1, t * 3.1 - .05)
        for q in (x - .95, x + n * 2 - 1.2):
            self.box(q, 0, q + .25, (tiers - 1) * 3.1)

    def roof(self, x0, x1, y, h, over=.8):
        self.poly([(x0 - over, y - .5), (x1 + over, y - .5), (x1 + over, y), ((x0 + x1) / 2, y + h), (x0 - over, y)])

    def hole(self, x0, y0, x1, y1):
        self.box(x0, y0, x1, y1, BACK)


def hoist(v):
    s = Sheet(20, 3)
    s.line([(-20, .5), (-5, .5), (-5, 2.5)], .45, PIPE)
    if v == 0:      # the wheel in the house's open gable
        s.box(-5.5, 0, 5.5, 9); s.roof(-5.5, 5.5, 9, 7.5); s.disc(0, 8.2, 4.7, BACK); s.wheel(0, 8.2, 4.1); s.box(-1, 0, 1, 2.3, BACK); top = (0, 12.2)
    elif v == 1:    # a high timber stand over a small house
        s.box(-5.5, 0, 1, 4); s.roof(-5.5, 1, 4, 3)
        for a, b in ((1.6, 3.6), (8.4, 6.4)): s.line([(a, 0), (b, 13)], .6)
        s.line([(2.4, 5), (7.6, 5)], .4); s.line([(2.4, 5), (6.9, 10)], .3); s.line([(7.6, 5), (3.1, 10)], .3); s.wheel(5, 13, 4); top = (5, 17)
    else:           # the wheel lies flat under a round hat
        s.box(-4.5, 0, 4.5, 6); s.poly([(-6.6, 6.9), (6.6, 6.9), (6.6, 7.9), (-6.6, 7.9)]); s.box(-.6, 6, .6, 11)
        for x in (-5.6, 5.6): s.line([(x * .76, 5.8), (x, 11)], .35)
        s.poly([(-7.4, 10.6), (7.4, 10.6), (2, 14.6), (0, 17), (-2, 14.6)]); s.box(-1, 0, 1, 2.3, BACK); top = (6.4, 7.4)
    s.line([top, (22, top[1] + 9)], .22); s.line([(13, top[1] + 9 * (13 - top[0]) / (22 - top[0])), (13, top[1] + 1.2)], .15); q = top[1] + 1.2; s.box(11.8, q - 1.6, 14.2, q)
    s.person(8 if v == 0 else 11 if v == 1 else 9)
    return s


def belt(v):
    s = Sheet(17, 1)
    s.drums(-15, 2)
    if v == 0:      # one long roof, the belt runs out under its eaves
        s.box(-8.5, 0, 1.5, 7); s.roof(-8.5, 1.5, 7, 5); s.wheel(6, 5.5, 3.4, 6); s.line([(3.4, 0), (6, 5.5), (8.6, 0)], .5); s.line([(6, 8.9), (18, 3.4)], .22); s.line([(6, 2.1), (18, 1.6)], .22); s.line([(-10, 5.2), (-8, 5.2)], .5)
    elif v == 1:    # a tower; the belt comes down from its head
        s.box(-7.5, 0, -.5, 11); s.roof(-7.5, -.5, 11, 4); s.disc(-1.2, 9.2, 2.3, BACK); s.wheel(-1.2, 9.2, 1.9, 5); s.line([(-.9, 11.1), (18, 3.2)], .22); s.line([(-1.6, 7.3), (18, 1.6)], .22); s.line([(-10, 5.2), (-7, 5.2)], .5)
        for x in (6, 12): s.line([(x, 0), (x, 10.8 - (x + .9) * .418)], .35)
    else:           # no house: two wheels in an open frame, a lean roof over them
        s.wheel(-4, 5.2, 4.2, 8); s.wheel(6, 3.6, 2.4, 6)
        for x in (-9, 1.2, 9): s.line([(x, 0), (x, 11 - (x + 9) * .2)], .5)
        s.poly([(-10.5, 11.6), (11, 7.2), (11, 6.6), (-10.5, 10.8)]); s.line([(-4, 9.4), (6, 6)], .22); s.line([(-4, 1), (6, 1.2)], .22); s.line([(6, 6), (18, 3.2)], .22); s.line([(6, 1.2), (18, 1.6)], .22); s.line([(-10.4, 5.2), (-7, 5.2)], .5)
    s.wheel(18, 2.4, .85, 4); s.box(16.6, 0, 19.4, 1.3); s.person(14)
    return s


def clock(v):
    s = Sheet(29)
    def face(x, y, r):
        s.disc(x, y, r); s.disc(x, y, r * .86, BACK)
        for i in range(12):
            a = math.tau * i / 12; s.line([(x + math.cos(a) * r * .68, y + math.sin(a) * r * .68), (x + math.cos(a) * r * .88, y + math.sin(a) * r * .88)], .4)
        s.line([(x, y), (x - r * .32, y + r * .4)], .7); s.line([(x, y), (x + r * .55, y + r * .42)], .45); s.disc(x, y, .6)
    if v == 0:      # a face on four legs
        for x in (-5.5, 5.5): s.line([(x, 0), (x * .55, 12)], .9)
        s.line([(-4.6, 4), (4.6, 4)], .6); s.line([(-4.6, 4), (3.3, 10.5)], .4); s.line([(4.6, 4), (-3.3, 10.5)], .4); face(0, 18, 7.5); s.roof(-2, 2, 25.6, 2.4)
        s.line([(0, 10.5), (0, 5.4)], .2); s.disc(0, 5, .9)
    elif v == 1:    # a stone gate you can walk through
        s.box(-7, 0, -3.4, 13); s.box(3.4, 0, 7, 13); s.box(-7, 8.6, 7, 25); s.disc(0, 8.6, 3.4, BACK); s.disc(0, 17.4, 6.6, BACK); face(0, 17.4, 6.1); s.roof(-7, 7, 25, 3, .6)
    else:           # a bare ring between two masts, its weights hanging far down
        for x in (-7, 7): s.line([(x, 0), (x, 27)], .8)
        s.line([(-8, 26.4), (8, 26.4)], .8); s.line([(0, 26), (0, 23)], .4); face(0, 17, 6.2)
        for x, y in ((-2, 4), (2, 7)): s.line([(x, 11.5), (x, y + 1)], .2); s.box(x - .7, y - 1.4, x + .7, y + 1)
        s.line([(-7, 3), (7, 3)], .5)
    s.person(10)
    return s


def furnace(v):
    s = Sheet(30)
    if v == 0:      # a bottle
        s.poly([(-8, 0), (8, 0), (7.2, 8), (4.6, 13), (2.4, 17), (2.2, 28), (-2.2, 28), (-2.4, 17), (-4.6, 13), (-7.2, 8)])
        for y, w in ((8, 7.8), (17, 3), (24, 2.8)): s.box(-w, y - .4, w, y + .4)
    elif v == 1:    # rings like a beehive, a bent copper throat
        for i in range(6): s.poly([(-(8.2 - i * i * .16), i * 2.5), (8.2 - i * i * .16, i * 2.5), (8.0 - i * i * .16, i * 2.5 + 2.2), (-(8.0 - i * i * .16), i * 2.5 + 2.2)]); s.box(-(7.6 - i * i * .16), i * 2.5 + 2, 7.6 - i * i * .16, i * 2.5 + 2.6)
        s.line([(0, 14), (0, 22), (5, 26)], 3.2); s.poly([(3.2, 27.2), (6.2, 23.8), (8.2, 26), (5.4, 29)])
    else:           # a low square oven under a wide hood
        s.box(-8.3, 0, 8.3, 6.5); s.poly([(-8.8, 9), (8.8, 9), (1.9, 18), (1.9, 28), (-1.9, 28), (-1.9, 18)]); s.box(-2.8, 26.6, 2.8, 27.6)
        for x in (-7.6, 7.6): s.box(x - .5, 6, x + .5, 9.4)
    s.poly([(-2.6, 0), (2.6, 0), (2.6, 3.4), (1.4, 5), (-1.4, 5), (-2.6, 3.4)], "#d9a35c"); s.person(11)
    return s


def bellows(v):
    s = Sheet(15)
    if v == 0:      # one lung, straight up and down
        s.box(-6, 0, 6, 1.4)
        for i in range(6): s.poly([(-4.6, 1.4 + i * 1.4), (-5.9, 2.1 + i * 1.4), (-4.6, 2.8 + i * 1.4), (4.6, 2.8 + i * 1.4), (5.9, 2.1 + i * 1.4), (4.6, 1.4 + i * 1.4)])
        s.box(-6, 9.6, 6, 10.6); s.box(-1, 10.6, 1, 12)
        for x in (-6.6, 6.6): s.line([(x, 0), (x, 12.6)], .4)
    elif v == 1:    # a wedge like the one beside every hearth, a stone on its lid
        s.box(-8, 0, 8, 1.2)
        for i in range(7): a = math.radians(i * 5.6); b = math.radians(i * 5.6 + 3.8); s.poly([(-6.5, 1.4), (-6.5 + 13.5 * math.cos(a), 1.4 + 13.5 * math.sin(a)), (-6.5 + 14.3 * math.cos((a + b) / 2), 1.4 + 14.3 * math.sin((a + b) / 2)), (-6.5 + 13.5 * math.cos(b), 1.4 + 13.5 * math.sin(b))])
        a = math.radians(39); s.line([(-6.5, 1.4), (-6.5 + 14 * math.cos(a), 1.4 + 14 * math.sin(a))], .8); s.poly([(1.6, 8.6), (3.9, 10.5), (2.7, 12), (.4, 10.1)]); s.line([(-6, 1.6), (-10, 2.2)], 1.1)
    else:           # two lungs under one beam: one breathes in while the other breathes out
        s.box(-8, 0, 8, 1)
        for x, n in ((-4.2, 6), (4.2, 3)):
            for i in range(n): s.poly([(x - 2.5, 1 + i), (x - 3.4, 1.5 + i), (x - 2.5, 2 + i), (x + 2.5, 2 + i), (x + 3.4, 1.5 + i), (x + 2.5, 1 + i)])
            s.box(x - 3.4, 1 + n, x + 3.4, 1.7 + n)
        s.line([(0, 0), (0, 11)], .7); s.line([(-5, 12.5), (5, 9.5)], .6); s.line([(-4.2, 12.2), (-4.2, 7.5)], .3); s.line([(4.2, 9.7), (4.2, 4.5)], .3)
    s.person(10.5)
    return s


def tally(v):
    s = Sheet(17)
    def number(x, y, r, text):
        s.box(x - r * .8, y - r, x + r * .8, y + r, BACK); a = s.p(x, y); s.d.text(a, text, font=font(int(r * 1.7 * s.k)), fill=INK, anchor="mm")
        for g in (-1, 1): s.box(x - r * .95, y + g * r - .12, x + r * .95, y + g * r + .12, SOFT)
    if v == 0:      # a wall: kites out above, kites home below
        s.box(-9, 0, 9, 12); s.roof(-9, 9, 12, 2.4)
        for row, text in ((8.8, "214"), (4.2, "195")):
            for i, c in enumerate(text): number(-3.6 + i * 3.6, row, 1.8, c)
    elif v == 1:    # two round towers, one for out and one for home
        for x, text in ((-5, "214"), (5, "195")):
            s.box(x - 3, 0, x + 3, 13.6); s.roof(x - 3, x + 3, 13.6, 2.6, .5)
            for i, c in enumerate(text): number(x, 11.4 - i * 3.6, 1.6, c)
        s.box(-3, 5.6, 3, 6.8)
    else:           # the gate every kite passes, the great hammer between the numbers
        for x in (-9, 9): s.box(x - 1.6, 0, x + 1.6, 9)
        s.box(-11, 8.4, 11, 14)
        for x0, text in ((-8.4, "214"), (3.4, "195")):
            for i, c in enumerate(text): number(x0 + i * 2.5, 11.2, 1.35, c)
        s.line([(0, 14), (0, 16.2)], .6); s.line([(0, 8.4), (0, 5)], .7); s.box(-1.7, 3.6, 1.7, 5.4)
    s.person(0 if v == 0 and False else 12.5)
    return s


ROWS = [
    ("Honey hoist, Doorstep. Dead: the long pipe is green", hoist, ("Wheel in the gable", "High stand", "Flat wheel under a hat")),
    ("Belt house, Shrug. Drives nine potters' wheels", belt, ("Long roof", "Tower", "Open frame")),
    ("Harbour clock, Sunday. The only thing that moves there", clock, ("On four legs", "Gate", "Ring between masts")),
    ("Furnace, Ladle", furnace, ("Bottle", "Beehive, bent throat", "Wide hood")),
    ("Furnace bellows, Ladle", bellows, ("One lung", "Hearth bellows", "Two lungs, in turn")),
    ("The Tally, Halfloaf. Kites out, kites home", tally, ("Wall", "Two towers", "Gate with hammer")),
]
GAP, HEAD = 14, 46
out = Image.new("RGB", (3 * W + 4 * GAP, 70 + len(ROWS) * (H + HEAD + GAP)), "white")
d = ImageDraw.Draw(out)
d.text((GAP, 18), "Six machines, three shapes each. Choose one letter for each row. The figure is 1.70 m tall.", font=font(30), fill=INK)
for r, (title, draw, names) in enumerate(ROWS):
    y = 70 + r * (H + HEAD + GAP)
    d.text((GAP, y + 8), f"{r + 1}  {title}", font=font(26), fill=INK)
    for v in range(3):
        x = GAP + v * (W + GAP)
        out.paste(draw(v).im.resize((W, H), Image.LANCZOS), (x, y + HEAD))
        d.text((x + 12, y + HEAD + 8), f"{'ABC'[v]}  {names[v]}", font=font(24), fill=INK)
out.save(sys.argv[1])
