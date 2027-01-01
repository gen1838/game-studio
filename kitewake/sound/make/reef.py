"""The bells that Ilka has hung on the reef, from real recordings (recordings/ABOUT.txt). They are only played faster or
slower, layered, filtered and damped; no tone is added. The owner chose both by ear: the whole one (D67) and the cracked
one (D71). Do not change them. Each kind has its own files and its own function, so either can be replaced alone."""
import notes
from synth import *

# The tubular bell of each note, and how fast the gong plays so that its hum lies two octaves below.
TAKES = {"low": ("TB_hit_D4_v4_2", 1.027), "high": ("TB_hit_E4_v4_1", 1.153)}


@lru_cache(maxsize=50)
def recording(name):
    """A recording from the first moment of its stroke."""
    x = read(HERE / "recordings" / f"{name}.flac")
    loud = np.abs(x).max(1)
    return x[max(0, np.argmax(loud > loud.max() * 0.05) - secs(0.002)):]


def take(name, rate, length):
    """`rate`: how much faster it is played."""
    x = recording(name)
    at = np.arange(0, min(len(x) - 2, secs(length) * rate), rate)
    if rate > 1:
        x = shape(x, low(SR / 2 / rate * 0.95, 8))
    x = x[:int(at[-1]) + 4000]
    n = easy(len(x) + 2000)
    x = np.fft.irfft(np.fft.rfft(x, n, axis=0), n * 8, axis=0)[:len(x) * 8]
    y = np.stack([np.interp(at, np.arange(len(x)) / 8, x[:, ear]) for ear in (0, 1)], 1)
    return y / np.abs(y).max()


def fit(x, length, fade):
    y = np.zeros((secs(length), 2))
    n = min(len(y), len(x))
    y[:n] = x[:n]
    m = min(n, secs(fade))
    y[n - m:n] *= (np.cos(np.linspace(0, np.pi, m))[:, None] + 1) / 2
    return y


def add(y, x, at=0.0, loud=1.0):
    a = secs(at)
    n = min(len(x), len(y) - a)
    y[a:a + n] += x[:n] * loud
    return y


def stroke(which, rate=1.0):
    bell, hum = TAKES[which]
    return add(take(bell, rate, 5), take("gong_p", hum * rate, 5), 0, 0.13)


def whole(which):
    return ends(fit(stroke(which), 4.2, 1.8), 0.0004, 0.05)


def part(x, lo, hi, dies):
    """The tones between two frequencies, dying faster than they did: 60 dB in so many seconds on top."""
    y = shape(x, lambda f: low(hi, 24)(f) / (1 + (lo / f) ** 24))
    return y * np.exp(-6.908 * tt(len(y)) / dies)[:, None]


def loud(x, ms):
    n = secs(ms / 1000)
    return np.sqrt(np.convolve((x ** 2).mean(1), np.ones(n) / n, "same"))


def chatter(bell, first, rate, length):
    """The edges of the crack: a cymbal's metal, let through where they touch, in every fourth swing of the bell's
    lowest tone `first`, and only as long as it swings widely."""
    metal = shape(take("susCymb1_hit_stick_mp1", 0.95 * rate, length + 0.2), lambda f: low(9000, 2)(f) / (1 + (1300 / f) ** 6))
    metal = fit(metal, length, 0.1)
    level = loud(metal, 40)
    metal /= np.maximum(level, level.max() * 0.02)[:, None]  # its own fading evened out
    swing = shape(bell.mean(1), band(first, 0.5))
    count = np.cumsum(np.diff(np.concatenate([[0], (swing > 0).astype(int)])) == 1)
    touch = np.maximum(0, swing / np.maximum(loud(np.stack([swing] * 2, 1), 8), 1e-3 * np.abs(swing).max())) * (count % 4 == 0)
    wide = loud(bell, 12)
    y = metal * (touch ** 2 * np.clip((wide / wide.max() - 0.07) / 0.93, 0, 1) ** 0.8)[:, None]
    return y / np.abs(y).max()


def broken(which, rate, length=2.2):
    """The same bell with a crack: heavy, sour, soon over. The lowest tone leads, the middle one is 60 cents flat."""
    up = notes.REEF[which] / notes.REEF["low"]
    tube, hum = TAKES[which]
    clean, sour = take(tube, rate, length + 0.3), take(tube, rate * 0.965, length + 0.3)
    y = np.zeros((secs(length), 2))
    add(y, part(clean, 380 * up, 860 * up, 4.5), 0, 2.6)
    add(y, part(sour, 830 * up, 1330 * up, 2.5), 0, 0.55)
    add(y, part(clean, 1375 * up, 5000 * up, 0.8), 0, 0.3)
    y /= np.abs(y).max()
    edges = chatter(y, 588 * up * rate, rate, length)
    low_hum = take("gong_p", hum * rate, length)
    add(y, low_hum * np.exp(-6.9 * tt(len(low_hum)) / 3.5)[:, None], 0, 0.75)
    return y + edges


def cracked(which):
    """It says it twice, the second time harder and 45 cents flat."""
    y = np.zeros((secs(notes.REEF_TWICE + 2.2), 2))
    for at, strength, flat in ((0, 0.72, 0), (notes.REEF_TWICE, 1, 45)):
        x = broken(which, 2 ** (-flat / 1200))
        add(y, fit(x / np.abs(x).max(), 2.2, 0.9), at, strength)
    return ends(y, 0.0004, 0.15)


SHOTS = {}
for which in TAKES:
    SHOTS[f"reef_whole_{which}.ogg"] = lambda which=which: whole(which)
    SHOTS[f"reef_cracked_{which}.ogg"] = lambda which=which: cracked(which)
