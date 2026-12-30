"""Every sound that is not music. Each function returns samples; LIST says name, function and loudness."""
import numpy as np

import notes
from synth import *

LEVEL = -20.0  # Loudest 0.4 s of every one-shot. How loud it is in the game is set in mix.json, not here.


def put(y, x, at):
    i = secs(at)
    y[i:i + len(x)] += x[: max(0, len(y) - i)]
    return y


def hush(n, name, gain, spread=0.6):
    """Endless stereo air: a shared middle and two different sides."""
    mid, left, right = (noise(n, f"{name}/{p}", gain) for p in "mlr")
    return np.stack([mid * (1 - spread) + left * spread, mid * (1 - spread) + right * spread], 1)


def swell(n, name, depth, turns=(1, 2, 3, 5, 7)):
    """Slow rise and fall that also repeats without a seam."""
    r = rng(name)
    y = sum(np.sin(2 * np.pi * k * np.arange(n) / n + r.uniform(0, 6.3)) / k ** 0.6 for k in turns)
    return 1 + depth * y / np.max(np.abs(y))


# ---- air ----------------------------------------------------------------------------------------

def wind(kind):
    n = secs(12)
    free = dip(1900, 3600, 7)  # room for the whistle
    if kind == "calm":
        y = hush(n, "calm", both(band(230, 2.6), low(1200))) * swell(n, "calm/s", 0.5)[:, None]
        hum = 0
    elif kind == "level":
        y = hush(n, "level", both(band(430, 2.9), low(3000), free)) * swell(n, "level/s", 0.32)[:, None]
        hum = 0.055
    else:
        y = hush(n, "fast", both(band(820, 3.1), high(130), low(6500, 1), free)) * swell(n, "fast/s", 0.22, (2, 5, 9, 14, 23))[:, None]
        hum = 0.075
    if hum:  # the control lines sing, higher with more speed
        for i, f in enumerate((392.0, 587.3) if kind == "level" else (587.3, 880.0)):
            s = noise(n, f"line{kind}{i}", band(f, 0.035)) * swell(n, f"line/s{kind}{i}", 0.8, (1, 3, 4, 6))
            y += pan(s * hum * 6, -0.5 + i)
    return y


def cloth(n, name, rate, lowest=300, highest=1500, thump=0.5):
    """A run of flaps in a loop. rate in flaps a second."""
    r = rng(name)
    y = np.zeros((n, 2))
    count = int(round(n / SR * rate))
    for i in range(count):
        at = int((i + r.uniform(-0.28, 0.28)) * n / count) % n
        m = secs(r.uniform(0.06, 0.12))
        f = r.uniform(lowest, highest)
        x = shape(r.standard_normal(m), band(f, 1.8))
        x = x / np.std(x) * strike(m, 0.004, m / SR * 0.9) * 0.35
        x += thump * np.sin(2 * np.pi * r.uniform(80, 125) * tt(m)) * strike(m, 0.004, 0.07)
        x = ends(pan(x * r.uniform(0.45, 1), r.uniform(-0.7, 0.7)), 0.002, 0.01)
        index = (at + np.arange(m)) % n
        y[index] += x
    return shape(y, dip(1900, 3600, 5), True)


def flutter():
    n = secs(5)
    return cloth(n, "flutter", 11) + hush(n, "flutterair", band(260, 2)) * 0.05


def luff():
    """The cloth just begins to move: single soft flaps in little groups with rests between them. A slow climb
    lasts for minutes, so it is long, low and never regular."""
    n = secs(19)
    gusts = np.clip(swell(n, "luff/s", 0.9, (4, 7, 9, 13)), 0.12, None)
    return cloth(n, "luff", 4.2, 240, 800, 0.3) * gusts[:, None]


def moving_air(name, start, end, long, dark):
    """Air that goes somewhere: soft breaths, one into the next, each sliding from `start` to `end` Hz."""
    n = secs(18)
    r = rng(name)
    y = np.zeros((n, 2))
    count = 7  # with little between them, or the ear could not follow where each one goes
    for i in range(count):
        m = secs(long * r.uniform(0.85, 1.15))
        p = np.linspace(0, 1, m)
        f = start * (end / start) ** p * r.uniform(0.92, 1.09)
        x = moving_noise(m, f"{name}{i}", f, 60) + 0.45 * moving_noise(m, f"{name}h{i}", f * 1.5, 80)
        x = pan(x * np.sin(np.pi * p) ** 2 * r.uniform(0.7, 1), r.uniform(-0.45, 0.45))
        at = int((i + r.uniform(-0.18, 0.18)) * n / count) % n
        y[(at + np.arange(m)) % n] += x
    return shape(y, both(low(dark), dip(1900, 3600, 9)), True)


def warm_air():
    """It carries you: every breath rises, over a warm low floor."""
    y = moving_air("warm", 260, 780, 3.4, 1500)
    return y + hush(len(y), "warmfloor", band(190, 1.2)) * 0.10


def sinking_air():
    """It lets you down: every breath falls and ends hollow, and loose leaves tick."""
    y = moving_air("sinking", 560, 130, 3.4, 900)
    leaves = cloth(len(y), "leaves", 3.1, 900, 1500, 0.0) * swell(len(y), "leaves/s", 0.9, (2, 3, 5))[:, None]
    return y + leaves * 0.10


def rush():
    n = secs(4)
    y = cloth(n, "rush", 16, 500, 1700, 0.25) + hush(n, "rushair", band(620, 2.4)) * 0.16
    return y.mean(1)


def harbour_air():
    n = secs(24)
    y = hush(n, "harbour", both(band(260, 2.8), low(1400))) * swell(n, "harbour/s", 0.55)[:, None] * 0.10
    y += np.roll(cloth(n, "washing", 1.1, 260, 700, 0.18), secs(1), 0) * swell(n, "washing/s", 0.95, (1, 2, 3))[:, None] * 0.18
    for i, at in enumerate((3.1, 8.8, 15.2, 20.9)):
        y[secs(at):secs(at) + secs(0.9)] += pan(creak(0.9, f"hc{i}", 190 + 30 * i), (-0.6, 0.5, -0.2, 0.7)[i]) * 0.10
    return y


# ---- wood, rope, cloth ----------------------------------------------------------------------------

def knock(f0, name, ring=0.12, bright=1.0):
    """Wood struck by wood."""
    r = rng(name)
    n = secs(ring * 2.2 + 0.03)
    parts = [(q * r.uniform(0.985, 1.015), g * bright ** i, ring * d) for i, (q, g, d) in enumerate(((1, 1, 1), (1.83, .6, .7), (2.71, .45, .5), (4.1, .25, .3), (5.7, .12, .2)))]
    y = modes(n, parts, f0, 0.0008)
    m = secs(0.012)
    y[:m] += shape(r.standard_normal(m), band(f0 * 4, 2)) * strike(m, 0.0005, 0.009) * 0.6 * bright
    return ends(y / np.max(np.abs(y)), 0.0006, 0.01)


def creak(length, name, f0=240):
    """Rope or wood under load: many tiny slips, closer together, then slower."""
    r = rng(name)
    n = secs(length)
    y = np.zeros(n)
    at = 0.02
    while at < length - 0.04:
        p = at / length
        put(y, modes(secs(0.03), ((1, 1, .02), (2.7, .6, .014), (4.6, .3, .01)), f0 * (1 + 0.35 * np.sin(np.pi * p)) * r.uniform(.97, 1.03)) * r.uniform(.4, 1) * np.sin(np.pi * p) ** .6, at)
        at += (0.010 + 0.022 * abs(p - 0.45)) * r.uniform(0.8, 1.25)
    return ends(y / np.max(np.abs(y)))


def snap(length, name, start, end, width=700):
    """Air moved by cloth."""
    n = secs(length)
    p = np.linspace(0, 1, n)
    return moving_noise(n, name, start * (end / start) ** p, width) * np.sin(np.pi * p ** 0.55) ** 1.5


def slip():
    n = secs(0.62)
    y = snap(0.62, "slip", 1500, 380, 500) * 0.8
    put(y, thud(95, "slipt", 0.16), 0.0)
    for i, at in enumerate((0.02, 0.09, 0.15)):
        put(y, flap(f"slipf{i}", 700) * (0.7 - 0.15 * i), at)
    return ends(np.stack([y, np.roll(y, 40)], 1), 0.001, 0.08)


def flap(name, f=600):
    m = secs(0.09)
    x = shape(rng(name).standard_normal(m), band(f, 1.9))
    return ends(x / np.max(np.abs(x)) * strike(m, 0.003, 0.08), 0.001, 0.01)


def thud(f, name, ring=0.2):
    n = secs(ring * 1.6)
    return ends(tone(f * (1 + 0.5 * np.exp(-tt(n) / 0.02))) * strike(n, 0.002, ring), 0.001, 0.02)


def fire(take):
    n = secs(0.4)
    r = rng(f"fire{take}")
    f = 165 * r.uniform(0.95, 1.05)
    y = np.zeros(n)
    put(y, tone(f * (1 + 0.9 * np.exp(-tt(n) / 0.012))) * strike(n, 0.001, 0.20) * 0.9, 0)
    put(y, modes(n, ((2.02, .5, .16), (3.05, .35, .11), (4.12, .2, .08)), f) * 0.8, 0)
    put(y, knock(520, f"firek{take}", 0.05), 0.004)
    put(y, snap(0.2, f"fires{take}", 1500, 650, 600) * 0.4, 0.01)
    return ends(y, 0.0006, 0.05)


def click(take):
    y = np.zeros(secs(0.09))
    put(y, knock(930, f"click{take}", 0.022, 0.9), 0)
    put(y, knock(1240, f"clickb{take}", 0.015, 0.8) * 0.5, 0.016)
    return ends(y, 0.0005, 0.01)


def burst():
    y = np.zeros(secs(0.62))
    for i in range(6):
        f = 700 * 2 ** (i * 2 / 12)
        put(y, knock(f, f"burst{i}", 0.03, 0.9) * (0.55 + 0.09 * i), 0.055 * i)
    return ends(put(y, pluck("D5", 0.3, 0.6) * 0.35, 0.33), 0.0005, 0.05)


def bolt_pass(take):
    n = secs(0.42)
    p = tt(n) / 0.42
    centre = 1650 - 1000 / (1 + np.exp(-(p - 0.42) * 16))
    e = np.exp(-((p - 0.42) / 0.16) ** 2)
    y = moving_noise(n, f"pass{take}", centre, 260) * e + 0.35 * tone(centre * 0.82) * e ** 2
    return ends(y, 0.02, 0.05)


def hit_you(take):
    """A bolt through your own cloth: a punch low in the body, then a short rip."""
    n = secs(0.5)
    y = np.zeros(n)
    put(y, thud(70 + 6 * take, f"hy{take}", 0.24) * 1.0, 0)
    put(y, flap(f"hyf{take}", 520) * 0.9, 0.0)
    put(y, rip(0.2, f"hyr{take}", 34) * 0.55, 0.03)
    return ends(np.stack([y, np.roll(y, 25)], 1), 0.001, 0.06)


def hit_them(take):
    """Your bolt in someone else's cloth: short, dry, higher. An answer, not a danger."""
    y = np.zeros(secs(0.24))
    put(y, knock(610 + 40 * take, f"ht{take}", 0.05), 0)
    put(y, flap(f"htf{take}", 1100) * 0.8, 0.006)
    return ends(y, 0.0006, 0.04)


def rip(length, name, count=60):
    """Threads giving way one after another."""
    r = rng(name)
    n = secs(length)
    y = np.zeros(n)
    for at in np.sort(r.beta(1.3, 1.7, count)) * (length - 0.03):
        m = secs(r.uniform(0.005, 0.018))
        x = shape(r.standard_normal(m), band(r.uniform(700, 1900) * (1.25 - 0.6 * at / length), 1.6))
        put(y, x / np.max(np.abs(x)) * strike(m, 0.001, m / SR) * r.uniform(0.4, 1), at)
    return ends(y / np.max(np.abs(y)))


def tear():
    y = np.zeros(secs(1.1))
    put(y, rip(0.85, "tear", 170), 0)
    put(y, thud(60, "teart", 0.35) * 0.6, 0)
    for i in range(5):
        put(y, flap(f"tearf{i}", 420) * (0.7 - 0.1 * i), 0.5 + 0.1 * i)
    return ends(np.stack([y, np.roll(y, 60)], 1), 0.001, 0.1)


def land(take):
    y = np.zeros(secs(1.1))
    put(y, thud(82 - 6 * take, f"land{take}", 0.3), 0)
    put(y, knock(175 + 14 * take, f"landk{take}", 0.17) * 0.8, 0.002)
    put(y, knock(240, f"landk2{take}", 0.1) * 0.5, 0.11)
    scrape = noise(secs(0.6), f"lands{take}", band(480, 2)) * curve(secs(0.6), [(0, 0), (0.08, 1), (0.6, 0)]) * 0.10
    put(y, scrape, 0.09)
    put(y, creak(0.55, f"landc{take}", 210) * 0.22, 0.34)
    return ends(y, 0.0008, 0.08)


def take_off():
    y = np.zeros(secs(0.9))
    put(y, creak(0.3, "off", 260) * 0.3, 0)
    put(y, snap(0.6, "offs", 320, 900, 380) * 0.8, 0.2)
    put(y, flap("offf", 480), 0.27)
    put(y, thud(88, "offt", 0.2) * 0.6, 0.27)
    return ends(y, 0.002, 0.1)


def rope(caught):
    if caught:
        y = np.zeros(secs(0.75))
        put(y, thud(130, "ropet", 0.12), 0)
        put(y, knock(420, "ropek", 0.06) * 0.7, 0)
        put(y, creak(0.6, "ropec", 300) * 0.55, 0.05)
        return ends(put(y, pluck("D3", 0.6, 0.7, 0, "bass") * 0.5, 0), 0.0008, 0.1)
    n = secs(0.6)
    y = snap(0.6, "ropes", 500, 1300, 300) * 0.6
    spin = 0.5 + 0.5 * np.sin(2 * np.pi * np.cumsum(curve(n, [(0, 9), (0.6, 20)])) / SR)
    return ends(y * (0.35 + 0.65 * spin), 0.005, 0.12)


def stall():
    y = np.zeros(secs(0.95))
    put(y, snap(0.8, "stall", 700, 170, 300), 0)
    put(y, thud(64, "stallt", 0.3) * 0.8, 0.02)
    for i in range(5):
        put(y, flap(f"stallf{i}", 380) * 0.7 * (1 - 0.12 * i), 0.08 + 0.105 * i)
    return ends(np.stack([y, np.roll(y, 70)], 1), 0.002, 0.12)


def recover():
    y = np.zeros(secs(0.5))
    put(y, snap(0.4, "rec", 300, 950, 380) * 0.7, 0)
    put(y, flap("recf", 750), 0.16)
    put(y, thud(110, "rect", 0.14) * 0.7, 0.16)
    return ends(np.stack([y, np.roll(y, 40)], 1), 0.002, 0.08)


def cloud(entering):
    n = secs(1.1)
    p = np.linspace(0, 1, n)
    y = moving_noise(n, f"cloud{entering}", (620 * (0.28 ** p)) if entering else (190 * (3.6 ** p)), 240) * np.sin(np.pi * p ** (0.5 if entering else 1.4)) ** 2
    return ends(np.stack([y, np.roll(y, 90)], 1), 0.02, 0.2)


def fall(you):
    y = np.zeros(secs(2.2 if you else 1.4))
    if you:
        put(y, cloth(secs(1.5), "fallc", 9, 220, 700).mean(1) * ramp(secs(1.5), 1.4, 0), 0)
        put(y, snap(2.0, "falls", 700, 130, 260) * 0.7, 0)
        for i, note in enumerate(("D4", "A3", "D3")):
            put(y, pluck(note, 1.6, 0.7, 0, "bass") * 0.35, 0.12 + 0.24 * i)
        return ends(wet(y, room(1.2), 0.25)[: len(y)], 0.002, 0.4)
    put(y, rip(0.4, "fallr", 70) * 0.5, 0)
    put(y, snap(1.0, "fallr2", 900, 220, 300) * 0.6, 0.05)
    for i, note in enumerate(("D5", "A4")):
        put(y, pluck(note, 1.0, 0.5) * 0.4, 0.12 + 0.13 * i)
    return ends(y, 0.001, 0.25)


# ---- the warning ------------------------------------------------------------------------------------

def whistle(side):
    """Short, long. Two pipes a fourth apart, with a pea rattling in the long one. Nothing else in the game
    sits between 1.9 and 3.6 kHz for long. The side is carried by which ear gets it first and louder."""
    n = secs(0.68)
    pitch = curve(n, [(0, 2349), (0.10, 2349), (0.135, 2900), (0.18, 3136), (0.68, 3136)])
    trill = np.sin(2 * np.pi * 27 * tt(n)) * (tt(n) > 0.18)
    e = curve(n, [(0, 0), (0.006, 1), (0.085, 1), (0.10, 0), (0.135, 0), (0.145, 1), (0.60, 1), (0.665, 0), (0.68, 0)])
    f = pitch * (1 + 0.011 * trill)
    y = tone(f) + 0.62 * tone(f * 0.75) + 0.16 * tone(f * 2) + 0.10 * tone(f * 1.5)
    y = y * (1 - 0.30 * (0.5 + 0.5 * trill) * (tt(n) > 0.18)) + 0.10 * noise(n, "breath", band(2800, 0.9))
    y = ends(y * e, 0.004, 0.02)
    if side == 0:
        return np.stack([y, y], 1)
    late = secs(0.00062)
    far = shape(np.concatenate([np.zeros(late), y[:-late]]), low(1500, 1)) * 0.30
    return np.stack([far, y] if side > 0 else [y, far], 1)


def got_him():
    """A friend has your attacker in her sights: two short notes of the same length, falling, on a plain wooden pipe.
    Everything the attack whistle is not: that one rises, holds its second note and rattles. It also stays below
    the whistle's band, and is over before anybody could wait for more."""
    y = np.zeros(secs(0.42))
    for at, note in ((0, "F#6"), (0.19, "D6")):
        n = secs(0.12)
        f = curve(n, [(0, hz(note) * 0.985), (0.012, hz(note)), (0.12, hz(note))])
        e = curve(n, [(0, 0), (0.008, 1), (0.085, 0.85), (0.12, 0)])
        put(y, (tone(f) + 0.10 * tone(f * 2) + 0.03 * tone(f * 3) + 0.05 * noise(n, "got" + note, band(1300, 0.6))) * e, at)
    return ends(y, 0.002, 0.02)


# ---- bells --------------------------------------------------------------------------------------------

def strokes(note, times, ring, beat, bright, name, kind=HAND, tail=None):
    length = times[-1][0] + (tail or ring * 1.15)
    y = np.zeros(secs(length))
    for i, s in enumerate(times):
        x = bell(note, min(ring * 1.15, length - s[0]), ring, kind, bright, beat, name) * s[1]
        if len(s) > 2:  # caught by hand
            m = secs(s[2])
            x = x[: m + secs(0.05)] * np.concatenate([np.ones(m), ramp(secs(0.05), 1, 0)])
        put(y, x, s[0])
    return ends(y, 0.0005, 0.3)


def pilot(who):
    note, times, ring, beat, bright = notes.PILOTS[who]
    return strokes(note, times, ring, beat, bright, "pilot/" + who)


def false_bell():
    note, cents = notes.FALSE
    y = np.zeros(secs(3.0))
    put(y, bell(note, 2.4, 2.0, HAND, 0.95, 5.5, "false"), 0)
    return ends(put(y, bell(hz(note) * 2 ** (-cents / 1200), 2.5, 2.1, HAND, 0.95, 7.0, "false"), 0.42), 0.0005, 0.3)


def reef_bell(which, cracked):
    """Whole: one stroke that rings long and clean. Cracked: every tone is split in two that grate against each other,
    the edges of the crack buzz, it dies soon, and it says it twice, the second time harder and a little flat."""
    note = notes.REEF[which]
    if not cracked:
        return strokes(note, [(0, 1)], 3.6, 0.35, 0.8, "reef/" + which)
    y = np.zeros(secs(1.9))
    for at, strength, flat in ((0, 0.75, 0), (notes.REEF_TWICE, 1, 45)):
        f0 = hz(note) * 2 ** (-flat / 1200)
        r = rng(f"reef/cracked/{which}/{at}")
        n = secs(1.3)
        parts = []
        for i, (ratio, loud, share) in enumerate(HAND):
            loud *= 1.15 ** i
            parts += [(ratio, loud * 0.55, 0.95 * share ** 0.5), (ratio * (1.027 + 0.006 * i), loud * 0.45, 0.85 * share ** 0.5)]
        x = modes(n, parts, f0, 0.001)
        x /= np.max(np.abs(x))
        # The edges touch once in each swing, as long as it swings widely.
        touch = np.maximum(0, np.sin(2 * np.pi * f0 / 2 * tt(n))) ** 6
        x += shape(r.standard_normal(n) * touch, band(2300, 1.6)) * np.exp(-6.908 * tt(n) / 0.35) * 0.55
        y = put(y, x * strength, at)
    return ends(y, 0.0005, 0.3)


def harbour_bell(place):
    note = notes.HARBOURS[place]
    return strokes(note, [(0, 1), (1.25, 0.8)], 4.2, 0.7, 0.9, "harbour/" + place, TOWER, 3.4)


def great_bell():
    """Maud's. It has no side: both ears get different echoes at once."""
    y = strokes(notes.GREAT, [(0, 1)], 11, 0.45, 1.02, "great", TOWER, 9)
    y = put(y, thud(62, "greatt", 0.5) * 0.35, 0)
    w = wet(y, room(4.5, 1800, "valley"), 0.9)[: secs(10)]
    return ends(w, 0.001, 2.5)


def theme_bell(i):
    """Brushed by a wing, not hit: the start is soft."""
    y = bell(notes.THEME[i], 4.5, 4.2, HAND, 0.72, 0.6, "mother")
    y[: secs(0.02)] *= ramp(secs(0.02), 0.35, 1)
    y = put(y, flap(f"brush{i}", 900) * 0.05, 0)
    return ends(wet(y, room(1.6, 2600), 0.18)[: len(y)], 0.001, 0.8)


# ---- one sound for each speaker ------------------------------------------------------------------------

def speaker(who):
    y = np.zeros(secs(1.1))
    if who == "ilka":  # a wooden spoon on the rim of a bell
        put(y, knock(640, "spoon", 0.06), 0)
        put(y, knock(610, "spoon2", 0.06) * 0.8, 0.17)
        put(y, bell("D5", 0.85, 0.9, HAND, 0.5, 0.5, "spoonbell") * 0.22, 0.17)
    elif who == "vesna":  # a small polite cough behind a glove
        for at, long, f, g in ((0, 0.11, 185, 1.0), (0.21, 0.15, 170, 0.7)):
            m = secs(long)
            buzz = sum(np.sin(2 * np.pi * np.cumsum(curve(m, [(0, f * 1.15), (long, f * 0.85)])) / SR * k) / k ** 0.7 for k in range(1, 14))
            x = buzz * 0.35 + rng(f"cough{at}").standard_normal(m) * 1.1
            x = shape(x, lambda q: band(620, 0.7)(q) + 0.55 * band(1250, 0.5)(q) + 0.22 * band(2500, 0.6)(q))
            put(y, ends(x / np.max(np.abs(x)) * strike(m, 0.008, long * 1.1) * g, 0.003, 0.02), at)
    elif who == "pasco":  # the bee that is usually on him
        n = secs(0.95)
        f = curve(n, [(0, 214), (0.3, 236), (0.55, 222), (0.8, 246), (0.95, 238)]) * (1 + 0.012 * noise(n, "bee", low(9)))
        ph = 2 * np.pi * np.cumsum(f) / SR
        x = sum(np.sin(k * ph) / k ** 0.8 / (1 + (k * 230 / 900) ** 2) for k in range(1, 16)) * (1 + 0.25 * np.sin(2 * np.pi * 21 * tt(n)))
        x *= curve(n, [(0, 0), (0.12, 0.6), (0.5, 1), (0.8, 0.5), (0.95, 0)])
        where = curve(n, [(0, -0.6), (0.95, 0.5)])
        a = (where + 1) * np.pi / 4
        return ends(np.stack([x * np.cos(a), x * np.sin(a)], 1))
    elif who == "tam":  # the post stamp: ink, then paper
        put(y, flap("ink", 420) * 0.35, 0)
        put(y, thud(120, "stamp", 0.12), 0.2)
        put(y, knock(300, "stampk", 0.07) * 0.9, 0.2)
    elif who == "barnaby":  # prize medals knocking together
        r = rng("medals")
        for i, at in enumerate((0, 0.05, 0.12, 0.16, 0.25, 0.37)):
            put(y, modes(secs(0.3), ((1, 1, .22), (2.76, .5, .12), (5.4, .2, .06)), r.uniform(1100, 1700), 0.0008) * r.uniform(0.35, 1) * (1 - at), at)
        put(y, flap("ribbon", 500) * 0.4, 0.0)
    elif who == "maud":  # one more knot pulled tight
        put(y, creak(0.42, "knot", 330) * 0.8, 0)
        put(y, thud(105, "knott", 0.12) * 0.9, 0.42)
        put(y, knock(260, "knotk", 0.05) * 0.5, 0.42)
    elif who == "fergus":  # a pencil correcting someone's spelling
        for at, long, a, b in ((0, 0.13, 1500, 1000), (0.17, 0.11, 1000, 1500)):
            put(y, scratch(long, f"pen{at}", a, b), at)
        put(y, knock(1050, "pent", 0.02) * 1.2, 0.36)
    elif who == "jory":  # running in, and stopping almost in time
        for i, at in enumerate((0, 0.11, 0.21, 0.30)):
            put(y, thud(150 + 12 * (i % 2), f"foot{i}", 0.05) + 0 * tt(secs(0.08)), at)
            put(y, knock(330 + 25 * (i % 2), f"footk{i}", 0.035) * 0.5, at)
        m = secs(0.3)
        put(y, moving_noise(m, "skid", curve(m, [(0, 900), (0.3, 520)]), 300) * curve(m, [(0, 0), (0.04, 1), (0.3, 0)]) * 0.6, 0.38)
    last = np.nonzero(np.abs(y) > 1e-4)[0][-1]
    return ends(y[: last + secs(0.02)], 0.0006, 0.03)


def scratch(length, name, a, b):
    m = secs(length)
    grain = 0.55 + 0.45 * noise(m, name + "g", band(70, 1.5))
    return ends(moving_noise(m, name, curve(m, [(0, a), (length, b)]), 420) * np.abs(grain) * np.sin(np.pi * np.linspace(0, 1, m)) ** 0.5, 0.003, 0.01)


# ---- paper, text, menus ----------------------------------------------------------------------------------

def tick(take):
    return ends(knock(480 + 25 * take, f"tick{take}", 0.02, 0.6), 0.0008, 0.006)


def horn():
    """The tin horn pilots shout through: a small honk before a line in the air."""
    n = secs(0.26)
    f = curve(n, [(0, 270), (0.05, 294), (0.26, 285)])
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = sum(np.sin(k * ph) / k ** 0.6 for k in range(1, 20))
    x = shape(x, lambda q: band(880, 0.8)(q) + 0.6 * band(1500, 0.5)(q) + 0.15)
    return ends(x * curve(n, [(0, 0), (0.02, 1), (0.16, 0.7), (0.26, 0)]), 0.004, 0.03)


def paper(opening):
    y = np.zeros(secs(0.85 if opening else 0.4))
    r = rng(f"paper{opening}")
    for at in np.sort(r.uniform(0, len(y) / SR - 0.08, 46 if opening else 18)):
        m = secs(r.uniform(0.006, 0.03))
        x = shape(r.standard_normal(m), band(r.uniform(900, 1700), 1.6))
        put(y, x / np.max(np.abs(x)) * strike(m, 0.001, m / SR) * r.uniform(0.15, 1), at)
    put(y, snap(len(y) / SR, f"papers{opening}", 900, 1400, 500) * 0.35, 0)
    return ends(y, 0.003, 0.05)


def sign():
    y = np.zeros(secs(1.5))
    r = rng("sign")
    at = 0.02
    while at < 1.2:
        long = r.uniform(0.05, 0.15)
        put(y, scratch(long, f"sign{at}", r.uniform(900, 1500), r.uniform(900, 1500)) * r.uniform(0.6, 1), at)
        at += long + r.uniform(0.005, 0.05)
    return ends(put(y, knock(700, "signk", 0.03) * 0.9, 1.33), 0.002, 0.05)


def plucks(sequence, gap, length=0.7, soft=0.5, body="lute"):
    y = np.zeros(secs(gap * (len(sequence) - 1) + length))
    for i, note in enumerate(sequence):
        put(y, pluck(note, length, soft, 0, body), gap * i)
    return ends(y, 0.0008, length * 0.4)


def no():
    y = np.zeros(secs(0.3))
    put(y, knock(210, "no", 0.07), 0)
    return ends(put(y, knock(180, "no2", 0.07) * 0.9, 0.12), 0.0008, 0.03)


LOOPS = {
    "wind_calm.ogg": lambda: wind("calm"), "wind_level.ogg": lambda: wind("level"), "wind_fast.ogg": lambda: wind("fast"),
    "flutter.ogg": flutter, "luff.ogg": luff, "air_warm.ogg": warm_air, "air_sinking.ogg": sinking_air, "kite_rush.ogg": rush, "harbour_air.ogg": harbour_air,
}
SHOTS = {
    "whistle_left.wav": lambda: whistle(-1), "whistle_behind.wav": lambda: whistle(0), "whistle_right.wav": lambda: whistle(1),
    "got_him.wav": got_him, "slip.wav": slip, "stall.wav": stall, "recover.wav": recover, "cloud_in.wav": lambda: cloud(True), "cloud_out.wav": lambda: cloud(False),
    "tear.wav": tear, "take_off.wav": take_off, "line_throw.wav": lambda: rope(False), "line_catch.wav": lambda: rope(True),
    "spring_burst.wav": burst, "spring_full.wav": lambda: ends(put(np.zeros(secs(0.2)), knock(520, "full", 0.07), 0), 0.0006, 0.03),
    "spring_empty.wav": lambda: ends(put(np.zeros(secs(0.12)), knock(300, "empty", 0.03, 0.7), 0), 0.0006, 0.02),
    "fall_you.ogg": lambda: fall(True), "fall_them.ogg": lambda: fall(False),
    "opened.wav": lambda: plucks(("A4", "D5", "F#5"), 0.055, 0.8, 0.2), "closed.wav": lambda: plucks(("D5", "A4"), 0.08, 0.3, 0.8),
    "gate.wav": lambda: plucks(("D5", "A5"), 0.07, 0.6, 0.3), "goal.wav": lambda: plucks(("A4", "D5"), 0.13, 0.9, 0.5),
    "bell_false.ogg": false_bell, "bell_great.ogg": great_bell,
    "ui_move.wav": lambda: ends(knock(560, "move", 0.022, 0.7), 0.0006, 0.006), "ui_accept.wav": lambda: plucks(("D5", "A5"), 0.045, 0.28, 0.5),
    "ui_back.wav": lambda: plucks(("A4", "D4"), 0.05, 0.28, 0.6), "ui_no.wav": no, "page.wav": lambda: paper(False), "letter.wav": lambda: paper(True),
    "sign.wav": sign, "horn.wav": horn,
}
for i in range(3):
    SHOTS |= {f"fire_{i + 1}.wav": lambda i=i: fire(i), f"spring_{i + 1}.wav": lambda i=i: click(i), f"bolt_pass_{i + 1}.wav": lambda i=i: bolt_pass(i),
              f"hit_you_{i + 1}.wav": lambda i=i: hit_you(i), f"hit_them_{i + 1}.wav": lambda i=i: hit_them(i), f"land_{i + 1}.wav": lambda i=i: land(i),
              f"text_{i + 1}.wav": lambda i=i: tick(i)}
for i in range(6):
    SHOTS[f"theme_bell_{i + 1}.ogg"] = lambda i=i: theme_bell(i)
for who in notes.PILOTS:
    SHOTS[f"pilot_{who}.ogg"] = lambda who=who: pilot(who)
    SHOTS[f"speaker_{who}.wav"] = lambda who=who: speaker(who)
for which in notes.REEF:
    SHOTS[f"reef_whole_{which}.ogg"] = lambda which=which: reef_bell(which, False)
    SHOTS[f"reef_cracked_{which}.ogg"] = lambda which=which: reef_bell(which, True)
for place in notes.HARBOURS:
    SHOTS[f"harbour_{place}.ogg"] = lambda place=place: harbour_bell(place)


def make(only=""):
    import steam  # here, because it is built from the pieces above
    loops = LOOPS | steam.LOOPS
    for name, build in {**loops, **SHOTS, **steam.SHOTS}.items():
        if only and only not in name:
            continue
        loop = name in loops
        steady = loop and name not in steam.LOOPS  # a machine is mostly quiet, so its loudest moment counts
        x = level(build(), LEVEL - (4 if steady else 0), -1.5, loudness if steady else momentary)
        write(name, x, 5)
        print(f"{name:26} {len(x) / SR:5.2f} s  {(loudness if steady else momentary)(twice(x)):6.1f} LUFS  peak {peak(x):5.1f} dB", flush=True)
