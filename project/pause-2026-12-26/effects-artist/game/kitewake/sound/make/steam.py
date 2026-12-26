"""Steam, copper and clockwork (decision D24). Small, old, often mended machines, never an engine room.
Steam hisses where the whistle lives, so everything here goes through `clear`: 16 dB less from 1.9 to 3.6 kHz.
The hiss you hear is below that band (breath) and above it (sss)."""
from effects import creak, flap, hush, knock, put, thud
from synth import *

clear = both(dip(1750, 3900, 16), low(9500, 1))


def steam(length, name, attack=0.02, low_part=1.0, high_part=1.0):
    """A jet that opens quickly and dies away: breath below the whistle's band, sss above it."""
    n = secs(length)
    fall = curve(n, [(0, 0), (attack, 1), (length * 0.35, 0.55), (length * 0.75, 0.16), (length, 0)])
    breath = noise(n, name + "/b", band(720, 2.0)) * low_part
    sss = noise(n, name + "/s", band(5600, 0.8)) * high_part * 0.34
    flutter = 1 + 0.16 * noise(n, name + "/f", low(24))
    return shape((breath + sss * fall ** 0.5) * fall * flutter, clear) * 0.3


def hiss(take):
    """House steam: a leak, a longer leak, and three small puffs with a beat. It means somebody is home."""
    if take == 2:
        y = np.zeros(secs(1.3))
        for i in range(3):
            put(y, steam(0.42, f"puff{i}", 0.03, 1.0, 0.8) * (0.9 - 0.14 * i), 0.36 * i)
        return ends(y, 0.004, 0.1)
    return ends(steam((0.9, 1.2)[take], f"hiss{take}", (0.03, 0.09)[take], 0.8, 1.0), 0.004, 0.12)


def chuff(name, f=420, length=0.26, strength=1.0):
    """One breath of a small engine."""
    n = secs(length)
    x = noise(n, name, band(f, 1.7)) * curve(n, [(0, 0), (0.018, 1), (length * 0.45, 0.4), (length, 0)])
    return put(shape(x, clear) * 0.32 * strength, thud(92, name + "t", 0.09) * 0.3 * strength, 0)


def valve():
    """The safety valve: a rattle, three quick breaths, then it lets go and sits down again with a clink."""
    y = np.zeros(secs(2.9))
    for i, at in enumerate((0, 0.07, 0.13, 0.18)):
        put(y, brass(1180, f"rattle{i}", 0.05) * (0.18 + 0.05 * i), at)
    for i, at in enumerate((0.20, 0.42, 0.61)):
        put(y, chuff(f"pop{i}", 520, 0.2, 0.7 + 0.15 * i), at)
    put(y, steam(1.75, "valve", 0.03, 1.0, 1.1) * 1.15, 0.78)
    put(y, brass(1040, "seat", 0.12) * 0.35, 2.45)
    return ends(shape(y, clear), 0.002, 0.2)


def brass(f, name, ring=0.2):
    """Small brass or copper struck: a clink that is no bell. Its parts do not make a note."""
    r = rng(name)
    n = secs(ring * 1.6 + 0.02)
    y = modes(n, ((1, 1, ring), (1.47, .7, ring * .7), (2.09, .30, ring * .45), (4.9, .22, ring * .25)), f * r.uniform(.98, 1.02), 0.0008)
    return ends(y / np.max(np.abs(y)), 0.0006, 0.01)


def tick(name, high=True):
    """One tooth of a big slow gear against its pawl: wood carries it, brass answers."""
    y = np.zeros(secs(0.16))
    put(y, knock(390 if high else 310, name, 0.035, 0.8), 0)
    return put(y, brass(1420 if high else 1190, name + "b", 0.05) * 0.16, 0.003)


class Machine:
    """A place sound that comes round without a seam. Times in seconds."""

    def __init__(self, name, seconds):
        self.name, self.n, self.y, self.r = name, secs(seconds), np.zeros(secs(seconds)), rng("machine/" + name)
        self.length = seconds

    def at(self, second, x, gain=1.0, human=0.012):
        i = int(second * SR + self.r.normal(0, human) * SR) % self.n
        index = (i + np.arange(len(x))) % self.n
        np.add.at(self.y, index, x * gain * self.r.uniform(0.85, 1.1))

    def under(self, gain, level_=0.05, depth=0.3):
        """The steady air or rumble below everything."""
        x = noise(self.n, self.name + "/u", gain)
        slow = 1 + depth * noise(self.n, self.name + "/us", low(0.5))
        self.y += x * slow * level_

    def done(self):
        return shape(self.y, both(clear, high(55)), True)


def gears():
    """The harbour's slow works: a gear, and now and then a winch paying out four teeth."""
    m = Machine("gears", 16)
    for i in range(16):
        m.at(i, tick(f"g{i % 5}", i % 2 == 0), 0.5 if i % 2 == 0 else 0.38, 0.004)
    for i in range(4):
        m.at(5.45 + 0.16 * i, tick(f"w{i}", True), 0.34)
    m.at(5.4, creak(0.7, "winch", 220), 0.10)
    m.at(11.5, creak(0.6, "winch2", 260), 0.08)
    return m.done()


# ---- One machine for each island: project/story/kitewake.md, section 2b ---------------------------------

def doorstep():
    """Pasco's honey hoist, which has no mender. It coughs, and then nothing."""
    m = Machine("doorstep", 19)
    for i, (at, strong) in enumerate(((1.0, 0.5), (1.42, 0.8), (1.70, 0.45), (2.45, 0.7), (2.66, 0.25))):
        m.at(at, chuff(f"cough{i}", 380 - 25 * i, 0.22, strong))
    m.at(1.05, brass(980, "hoist", 0.05), 0.10)
    m.at(2.7, creak(0.8, "hoistc", 200), 0.12)
    m.at(3.5, steam(1.1, "hoists", 0.2, 0.8, 0.25), 0.30)
    for i, at in enumerate((7.2, 9.1, 11.6, 15.0)):  # water dripping where the pipe leaks
        m.at(at, knock(760 + 60 * (i % 2), f"drip{i}", 0.02, 0.5), 0.10)
    return m.done()


def shrug():
    """Nine potters' wheels on one belt: the join slaps the wood each time round, and the clay hums."""
    m = Machine("shrug", 12)
    for i in range(10):
        m.at(i * 1.2, flap(f"belt{i % 4}", 520), 0.42, 0.02)
        m.at(i * 1.2 + 0.012, knock(230, f"beltk{i % 3}", 0.05, 0.6), 0.22, 0.004)
        m.at(i * 1.2 + 0.62, flap(f"beltb{i % 3}", 360), 0.12, 0.02)
    t = np.arange(m.n) / m.n
    for i, f in enumerate((98.0, 146.8, 196.5)):  # whole turns in the loop, so the hum has no seam
        turns = round(f * m.length)
        slow = 1 + 0.45 * np.sin(2 * np.pi * (3 + 2 * i) * t + i)
        m.y += np.sin(2 * np.pi * turns * t + 0.4 * np.sin(2 * np.pi * 10 * t)) * slow * (0.035, 0.026, 0.014)[i]
    m.under(band(420, 1.4), 0.018)
    return m.done()


def sunday():
    """The harbour clock on a dead island. Nothing else moves. It is right: one stroke each second."""
    m = Machine("sunday", 8)
    for i in range(8):
        y = np.zeros(secs(0.5))
        put(y, knock(250 if i % 2 == 0 else 212, "clock" + "ab"[i % 2], 0.08, 0.7), 0)
        put(y, knock(520, "pawl" + "ab"[i % 2], 0.025, 0.6) * 0.35, 0.045)
        put(y, brass(860, "clockb" + "ab"[i % 2], 0.22) * 0.05, 0.002)
        m.at(i + 0.02, y, 0.5, 0)
    return m.done()


def breath(length, name, inward):
    """Leather lungs. In: higher and rising through the valve. Out: low, wide, with the fire behind it."""
    n = secs(length)
    p = np.linspace(0, 1, n)
    centre = 330 + 330 * p if inward else 620 * 0.42 ** p
    x = moving_noise(n, name, centre, 260 if inward else 380) * np.sin(np.pi * p ** (1.2 if inward else 0.6)) ** 1.3
    if not inward:
        x += noise(n, name + "/fire", band(170, 1.8)) * np.sin(np.pi * p ** 0.7) ** 2 * 0.5
    return ends(x, 0.02, 0.05) * (0.45 if inward else 0.8)


def ladle():
    """Ilka's furnace bellows, as big as a house."""
    m = Machine("ladle", 13)
    for i in range(2):
        m.at(i * 6.5 + 0.2, breath(2.5, f"in{i}", True))
        m.at(i * 6.5 + 2.75, creak(0.35, f"leather{i}", 150), 0.12)
        m.at(i * 6.5 + 3.0, breath(3.1, f"out{i}", False))
        m.at(i * 6.5 + 2.9, knock(120, f"valve{i}", 0.12, 0.5), 0.20)
    m.under(band(140, 1.6), 0.03)
    return m.done()


def clack(name="clack"):
    """The Tally's number wheel: one brass clack for each kite that comes home."""
    y = np.zeros(secs(0.45))
    put(y, brass(720, name + "a", 0.05) * 0.4, 0)
    put(y, knock(340, name + "k", 0.06, 0.9), 0.055)
    put(y, brass(1130, name + "b", 0.16) * 0.22, 0.057)
    return ends(y, 0.0006, 0.05)


def halfloaf():
    """Maud's Tally on an ordinary day: a few kites out, a few home, a small wheel turning behind."""
    m = Machine("halfloaf", 21)
    for i, at in enumerate((2.0, 2.9, 9.4, 14.1, 14.8, 15.7)):
        m.at(at, clack(f"tally{i % 3}"), 0.5)
    for i in range(42):
        m.at(i * 0.5, knock(610, f"small{i % 4}", 0.012, 0.4), 0.045)
    return m.done()


def long_breath():
    """Warm floors: hot water finds the cold pipe, and the house knocks."""
    m = Machine("long_breath", 23)
    for start, count, f in ((1.0, 6, 300), (8.6, 3, 400), (13.2, 8, 262), (20.0, 2, 350)):
        at = start
        for i in range(count):
            m.at(at, brass(f * (1 - 0.012 * i), f"pipe{start}{i % 3}", 0.16), 0.5 * 0.9 ** i)
            m.at(at, thud(f * 0.42, f"pipet{start}", 0.07), 0.16 * 0.9 ** i, 0)
            at += 0.21 + 0.035 * i
    m.under(band(360, 1.8), 0.012, 0.5)
    return m.done()


def goat_island():
    """Otto's wool carder. A goat walks in the wheel, stops to think, and walks on."""
    m = Machine("goat", 17)
    at = 0.3
    for i in range(22):
        if i == 13:
            at += 3.0
        m.at(at, knock(280 + 45 * (i % 4 in (1, 2)), f"hoof{i % 4}", 0.045, 0.7), 0.34 if i % 2 == 0 else 0.24, 0.02)
        if i % 4 == 0:
            m.at(at + 0.1, creak(0.8, f"wheel{i % 8}", 165), 0.12)
        at += 0.52
    for i in range(3):
        m.at(8.0 + 0.3 * i, brass(1240, f"collar{i}", 0.03), 0.05)
    return m.done()


def stops():
    """Flight 22: Ilka lets the bellows go. Two breaths, each longer and lower, a hand on the leather, the
    last air out, and one stroke of wood. After it, nothing."""
    y = np.zeros(secs(9.5))
    put(y, breath(2.0, "s1", True) * 0.8, 0)
    put(y, breath(2.6, "s2", False) * 0.8, 2.0)
    put(y, breath(1.5, "s3", True) * 0.4, 4.6)
    put(y, creak(0.8, "s4", 130) * 0.22, 5.7)
    n = secs(2.9)
    p = np.linspace(0, 1, n)
    put(y, ends(moving_noise(n, "s5", 480 * 0.28 ** p, 260) * (1 - p) ** 1.4, 0.05, 0.3) * 0.42, 6.0)
    put(y, knock(118, "s6", 0.2, 0.5) * 0.30, 8.5)
    return ends(shape(y, clear), 0.02, 0.4)


PLACES = {"doorstep": doorstep, "shrug": shrug, "sunday": sunday, "ladle": ladle, "halfloaf": halfloaf, "long_breath": long_breath, "goat_island": goat_island}
SHOTS = {f"steam_{i + 1}.wav": lambda i=i: hiss(i) for i in range(3)} | {"steam_valve.wav": valve, "machine_stops.ogg": stops, "tally.wav": clack}
LOOPS = {"gears.ogg": gears} | {f"machine_{k}.ogg": f for k, f in PLACES.items()}
