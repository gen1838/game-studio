"""Instruments and tools for Kitewake's sounds. Numpy only. Everything random comes from a named seed."""
import os
import subprocess
import zlib
from functools import lru_cache
from pathlib import Path

import numpy as np

SR = 44100
SEED = 20261225
HERE = Path(__file__).resolve().parent
FILES = HERE.parent / "files"


def rng(name):
    return np.random.default_rng([SEED, zlib.crc32(str(name).encode())])


def secs(t):
    return int(round(t * SR))


def tt(n):
    return np.arange(n) / SR


def db(x):
    return 10.0 ** (x / 20.0)


NAMES = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}


def hz(note):
    """'F#5' to Hz. A4 is 440."""
    if not isinstance(note, str):
        return float(note)
    return 440.0 * 2 ** ((NAMES[note[:-1]] + 12 * (int(note[-1]) + 1) - 69) / 12)


# ---- shapes -------------------------------------------------------------------------------------

def ramp(n, a, b):
    """Raised-cosine move from a to b."""
    return a + (b - a) * (0.5 - 0.5 * np.cos(np.pi * np.linspace(0, 1, max(n, 1))))


def ends(x, fade_in=0.002, fade_out=0.01):
    """Silent first and last sample, so nothing clicks."""
    x = x.copy()
    i, o = max(secs(fade_in), 2), max(secs(fade_out), 2)
    shape = (lambda e: e[:, None]) if x.ndim == 2 else (lambda e: e)
    x[:i] *= shape(ramp(i, 0, 1))
    x[-o:] *= shape(ramp(o, 1, 0))
    return x


def strike(n, attack, t60):
    """Quick rise, then an even fall that is 60 dB down after t60 seconds."""
    e = np.exp(-6.908 * tt(n) / t60)
    a = max(secs(attack), 1)
    e[:a] *= ramp(a, 0, 1)[: len(e[:a])]
    return e


def curve(n, points):
    """Smooth line through (second, value) points."""
    at = [p[0] for p in points]
    return np.interp(tt(n), at, [p[1] for p in points])


# ---- filters, all done on the whole sound at once ------------------------------------------------

def easy(n, step=1):
    """The next length whose only factors are 2, 3 and 5, so that the transforms are quick."""
    while True:
        m = n
        for p in (2, 3, 5):
            while m % p == 0:
                m //= p
        if m == 1:
            return n
        n += step


def shape(x, gain, circular=False):
    """Filter by a gain curve gain(frequency). Circular keeps a loop a loop."""
    pad = 0 if circular else 4096
    y = np.pad(x, [(pad, easy(len(x) + 2 * pad) - len(x) - pad)] + [(0, 0)] * (x.ndim - 1)) if pad else x
    f = np.fft.rfftfreq(len(y), 1 / SR)
    g = gain(np.maximum(f, 1e-3))
    s = np.fft.rfft(y, axis=0) * (g[:, None] if x.ndim == 2 else g)
    y = np.fft.irfft(s, len(y), axis=0)
    return y[pad:pad + len(x)] if pad else y


def low(fc, order=2):
    return lambda f: 1 / np.sqrt(1 + (f / fc) ** (2 * order))


def high(fc, order=2):
    return lambda f: 1 / np.sqrt(1 + (fc / f) ** (2 * order))


def band(fc, octaves):
    return lambda f: np.exp(-0.5 * (np.log2(f / fc) / (octaves / 2)) ** 2)


def dip(lo, hi, depth_db):
    """Lowers one range by depth_db with soft edges: the room kept free for the whistle."""
    def g(f):
        inside = 1 / (1 + (lo / f) ** 8) / (1 + (f / hi) ** 8)
        return db(-depth_db * inside)
    return g


def both(*gains):
    return lambda f: np.prod([g(f) for g in gains], axis=0)


def noise(n, name, gain=None):
    """Noise that repeats without a seam after n samples."""
    x = rng(name).standard_normal(n)
    x = shape(x, gain, True) if gain else x
    return x / (np.sqrt(np.mean(x ** 2)) + 1e-12)


def moving_noise(n, name, centre, width):
    """Noise whose centre follows a curve (Hz); width in Hz."""
    slow = noise(n, name + "/a", low(width, 3))
    quad = noise(n, name + "/b", low(width, 3))
    phase = 2 * np.pi * np.cumsum(centre) / SR
    return (slow * np.sin(phase) + quad * np.cos(phase)) * 0.7


def tone(freq):
    """Sine that follows a frequency curve."""
    return np.sin(2 * np.pi * np.cumsum(freq) / SR)


# ---- instruments --------------------------------------------------------------------------------

def modes(n, parts, f0, attack=0.001):
    """Sum of ringing parts: (ratio, level, t60)."""
    y = np.zeros(n)
    t = tt(n)
    for i, (ratio, level, t60) in enumerate(parts):
        if f0 * ratio < SR * 0.45:
            y += level * np.sin(2 * np.pi * f0 * ratio * t + i * 0.7) * np.exp(-6.908 * t / t60)
    a = secs(attack)
    y[:a] *= ramp(a, 0, 1)
    return y


@lru_cache(maxsize=4000)
def pluck(note, length=2.6, soft=0.5, take=0, body="lute"):
    """A plucked gut string, two strings to a note, a hair apart."""
    f0 = hz(note)
    r = rng(f"pluck/{f0:.3f}/{take}/{body}")
    n = secs(length)
    t = tt(n)
    y = np.zeros(n)
    where = {"lute": 0.17, "bass": 0.22, "harp": 0.31}[body]
    ring = {"lute": 2.0, "bass": 2.6, "harp": 3.4}[body] * (220 / f0) ** 0.35
    count = int(min(36, 7000 / f0))
    for k in range(1, count + 1):
        fk = k * f0 * np.sqrt(1 + 6e-5 * k * k)
        level = abs(np.sin(np.pi * k * where)) / k ** (1.0 + 0.75 * soft) * r.uniform(0.8, 1.2)
        level *= 1 + 0.9 * np.exp(-((fk - 210) / 70) ** 2) + 0.6 * np.exp(-((fk - 430) / 110) ** 2)
        fall = ring / (1 + 0.10 * k ** 1.5)
        m = min(n, secs(fall * 1.2))
        e = np.exp(-6.908 * t[:m] / fall) * level
        for cents, share in ((-1.4, 0.55), (1.6, 0.45)):
            y[:m] += share * np.sin(2 * np.pi * fk * 2 ** (cents / 1200) * t[:m] + r.uniform(0, 0.6)) * e
    a = secs(0.0015 + 0.003 * soft)
    y[:a] *= ramp(a, 0, 1)
    m = secs(0.03)
    y[:m] += shape(r.standard_normal(m), band(900, 2.0)) * strike(m, 0.001, 0.02) * 0.10 * (1 - 0.6 * soft)
    y /= np.max(np.abs(y))
    return ends(y, 0.0008, min(0.4, length * 0.3))


@lru_cache(maxsize=2000)
def reed(note, length, soft=0.5, take=0, attack=0.09, release=0.22):
    """A small wooden reed pipe: slightly breathy, slightly unsteady."""
    f0 = hz(note)
    r = rng(f"reed/{f0:.3f}/{length:.3f}/{take}")
    n = secs(length + release)
    t = tt(n)
    wander = noise(n, f"reedw/{f0:.2f}/{take}", low(3))
    vib = np.clip((t - 0.35) / 0.6, 0, 1) * 5.5 * np.sin(2 * np.pi * r.uniform(4.6, 5.2) * t + r.uniform(0, 6))
    scoop = -22 * np.exp(-t / 0.045)
    cents = vib + 2.0 * wander + scoop
    phase = 2 * np.pi * np.cumsum(f0 * 2 ** (cents / 1200)) / SR
    y = np.zeros(n)
    levels = [1, 0.34, 0.46, 0.16, 0.20, 0.09, 0.08, 0.04, 0.035, 0.02]
    for k, level in enumerate(levels, 1):
        if k * f0 > 6500:
            break
        roll = 1 / np.sqrt(1 + (k * f0 / (1900 - 900 * soft)) ** 4)
        y += level * roll * np.sin(k * phase + r.uniform(0, 6))
    breath = shape(r.standard_normal(n), band(f0 * 2.2, 1.6))
    y = y * (1 + 0.05 * wander) + breath / np.std(breath) * 0.022
    e = np.ones(n)
    a, o = secs(attack), secs(release)
    e[:a] = ramp(a, 0, 1)
    e[-o:] = ramp(o, 1, 0)
    swell = curve(n, [(0, 0.85), (min(0.5, length * 0.4), 1.0), (length + release, 0.72)])
    y = y * e * swell
    return y / np.max(np.abs(y))


@lru_cache(maxsize=400)
def drone(note, length, take=0, bright=500, attack=1.6, release=1.8):
    """Low bowed string held by someone patient."""
    f0 = hz(note)
    n = secs(length + release)
    r = rng(f"drone/{f0:.2f}/{take}")
    y = np.zeros(n)
    t = tt(n)
    for cents in (-5, 0, 4):
        w = noise(n, f"dronew/{f0:.1f}/{take}/{cents}", low(1.2))
        phase = 2 * np.pi * np.cumsum(f0 * 2 ** ((cents + 2.5 * w) / 1200)) / SR
        for k in range(1, int(min(16, 3000 / f0)) + 1):
            y += np.sin(k * phase + r.uniform(0, 6)) / k / (1 + (k * f0 / bright) ** 2)
    y *= 1 + 0.10 * noise(n, f"droneb/{f0:.1f}/{take}", low(4))
    y += shape(r.standard_normal(n), band(f0 * 5, 1.5)) * 0.03
    e = np.ones(n)
    a, o = min(secs(attack), n // 2), min(secs(release), n // 2)
    e[:a] = ramp(a, 0, 1)
    e[-o:] = ramp(o, 1, 0)
    return y * e / np.max(np.abs(y))


HAND = ((1, 1.0, 1.0), (2.0, 0.42, 0.60), (3.0, 0.50, 0.42), (4.17, 0.16, 0.22), (5.43, 0.12, 0.15), (6.8, 0.06, 0.09), (8.2, 0.05, 0.06))
TOWER = ((0.5, 0.55, 1.6), (1, 0.8, 1.0), (1.19, 0.62, 0.85), (1.5, 0.22, 0.5), (2, 1.0, 0.62), (2.52, 0.20, 0.34), (2.67, 0.18, 0.3), (3.0, 0.30, 0.27), (4.0, 0.24, 0.18), (5.2, 0.12, 0.11), (6.4, 0.07, 0.08))


def bell(note, length=3.0, ring=2.2, kind=HAND, bright=1.0, beat=0.8, name="bell"):
    """A struck bell. `beat` is the slow shimmer of a bell that is not perfectly round, in Hz."""
    f0 = hz(note)
    n = secs(length)
    r = rng(f"{name}/{f0:.2f}")
    parts = []
    for i, (ratio, level, share) in enumerate(kind):
        level *= bright ** i * r.uniform(0.9, 1.1)
        spread = beat * (0.6 + 0.4 * i) / f0 if i else beat * 0.35 / f0
        parts += [(ratio, level * 0.62, ring * share), (ratio + spread, level * 0.38, ring * share * 0.93)]
    y = modes(n, parts, f0, 0.0012)
    m = secs(0.02)
    y[:m] += shape(r.standard_normal(m), band(min(f0 * 5, 5000), 1.4)) * strike(m, 0.0006, 0.012) * 0.25 * bright
    return ends(y / np.max(np.abs(y)), 0.0005, min(0.6, length * 0.3))


@lru_cache(maxsize=200)
def drum(kind="low", take=0, vel=1.0):
    """A frame drum: low is the palm in the middle, tap the fingers at the rim, brush the flat hand."""
    r = rng(f"drum/{kind}/{take}")
    if kind == "low":
        n = secs(0.75)
        f = 74 * (1 + 0.28 * np.exp(-tt(n) / 0.035)) * r.uniform(0.985, 1.015)
        y = tone(f) * strike(n, 0.003, 0.62)
        y += 0.42 * tone(f * 1.59) * strike(n, 0.002, 0.30) + 0.26 * tone(f * 2.14) * strike(n, 0.002, 0.2) + 0.12 * tone(f * 2.92) * strike(n, 0.002, 0.14)
        y += 0.10 * noise(n, f"dl{take}", band(420, 2)) * strike(n, 0.002, 0.07)
    elif kind == "tap":
        n = secs(0.28)
        f0 = 300 * r.uniform(0.97, 1.03)
        y = modes(n, ((1, 0.8, 0.16), (1.63, 0.6, 0.11), (2.3, 0.45, 0.08), (3.4, 0.22, 0.05)), f0)
        y += 0.22 * noise(n, f"dt{take}", band(1300, 1.6)) * strike(n, 0.001, 0.045)
    else:
        n = secs(0.34)
        y = noise(n, f"db{take}", band(700, 2.2)) * curve(n, [(0, 0), (0.05, 1), (0.12, 0.5), (0.34, 0)]) * 0.4
    return ends(y / np.max(np.abs(y)), 0.0008, 0.05)


# ---- rooms and mixing ---------------------------------------------------------------------------

@lru_cache(maxsize=20)
def room(seconds, dark=3200, name="room"):
    """The echo of a place, made from decaying noise, left and right different."""
    n = secs(seconds * 1.25)
    out = []
    for side in "lr":
        late = noise(n, f"{name}/{side}", both(low(dark), high(160))) * np.exp(-6.908 * tt(n) / seconds)
        soft = noise(n, f"{name}/{side}2", both(low(dark * 0.4), high(110))) * np.exp(-6.908 * tt(n) / (seconds * 1.2))
        build = np.clip(tt(n) / 0.018, 0, 1)
        x = (late * 0.7 + soft * 0.6) * build
        for i in range(7):
            at = secs(0.007 + 0.0085 * i + 0.004 * rng(f"{name}/{side}/{i}").random())
            x[at] += 6.0 * 0.75 ** i
        out.append(x / np.sqrt(np.sum(x ** 2)))
    return np.stack(out, 1)


def pan(x, where):
    """Mono to stereo at equal power. -1 left, 1 right."""
    a = (where + 1) * np.pi / 4
    return np.stack([x * np.cos(a), x * np.sin(a)], 1)


def wet(x, ir, amount, circular=False):
    """Adds the room. Circular: the tail of the end rings into the beginning, which makes a perfect loop."""
    if x.ndim == 1:
        x = np.stack([x, x], 1)
    n = len(x) if circular else easy(len(x) + len(ir))
    if circular and len(ir) > n:
        ir = ir[:n]
    y = np.fft.irfft(np.fft.rfft(x, n, axis=0) * np.fft.rfft(ir, n, axis=0), n, axis=0)
    dry = x if circular else np.pad(x, ((0, n - len(x)), (0, 0)))
    return dry + y * amount


class Loop:
    """A stretch of music that ends where it begins. Notes that ring past the end land on the start."""

    def __init__(self, name, beats, bpm):
        self.beat = easy(int(round(60 / bpm * SR / 2)) * 2, 2)
        self.n = self.beat * beats
        self.dry = np.zeros((self.n, 2))
        self.r = rng("loop/" + name)

    def add(self, x, beat, gain=1.0, where=0.0, human=0.006):
        at = int(round(beat * self.beat + self.r.normal(0, human) * SR)) % self.n
        y = (x if x.ndim == 2 else pan(x, where)) * gain
        while len(y):
            take = min(len(y), self.n - at)
            self.dry[at:at + take] += y[:take]
            y, at = y[take:], 0

    def finish(self, seconds=1.7, amount=0.32, dark=3000, clear=5.0):
        y = wet(self.dry, room(seconds, dark, "hall"), amount, True)
        return shape(y, both(high(38), dip(1900, 3600, clear)), True)


# ---- measuring and writing ----------------------------------------------------------------------

def k_weight(x):
    """ITU-R BS.1770 weighting, applied as a gain curve."""
    def biquad(f, b, a):
        z = np.exp(-2j * np.pi * f / 48000)
        return np.abs((b[0] + b[1] * z + b[2] * z * z) / (1 + a[0] * z + a[1] * z * z))
    return shape(x, lambda f: biquad(f, (1.53512485958697, -2.69169618940638, 1.19839281085285), (-1.69065929318241, 0.73248077421585)) *
                 biquad(f, (1.0, -2.0, 1.0), (-1.99004745483398, 0.99007225036621)))


def blocks(x, size=0.4, hop=0.1):
    y = k_weight(x if x.ndim == 2 else x[:, None])
    w, h = secs(size), secs(hop)
    if len(y) < w:
        y = np.pad(y, ((0, w - len(y)), (0, 0)))
    c = np.concatenate([np.zeros((1, y.shape[1])), np.cumsum(y ** 2, 0)])
    at = np.arange(0, len(y) - w + 1, h)
    return -0.691 + 10 * np.log10(np.sum((c[at + w] - c[at]) / w, 1) + 1e-12)


def loudness(x):
    """Integrated loudness in LUFS, with the standard's two gates."""
    b = blocks(x)
    b = b[b > -70]
    if not len(b):
        return -99.0
    power = lambda v: 10 * np.log10(np.mean(10 ** (v / 10)))
    b = b[b > power(b) - 10]
    return float(power(b))


def momentary(x):
    """Loudest 0.4 seconds, in LUFS: the fair number for a short sound."""
    return float(np.max(blocks(x, 0.4, 0.02)))


def peak(x):
    """True peak in dB, measured at four times the rate."""
    x = x if x.ndim == 2 else x[:, None]
    best = 0
    size = 2 ** 17
    for i in range(0, len(x), size - 400):
        part = x[i:i + size]
        if i and len(part) <= 400:
            break
        part = np.pad(part, ((0, easy(len(part)) - len(part)), (0, 0)))
        s = np.fft.rfft(part, axis=0)
        best = max(best, np.max(np.abs(np.fft.irfft(s, len(part) * 4, axis=0))) * 4)
    return float(20 * np.log10(best + 1e-12))


def level(x, lufs, top=-1.5, by=momentary):
    """Sets the loudness. Never above `top` dB true peak."""
    x = x * db(lufs - by(twice(x)))
    over = peak(x) - top
    return x * db(-over) if over > 0 else x


def write(name, x, quality=4, folder=FILES):
    """WAV when the name ends in .wav, else OGG. The same input gives the same bytes. Made elsewhere and moved
    into place when complete, because others build from this folder at the same time."""
    path = Path(folder) / name
    part = HERE / "part" / f"{os.getpid()}-{name}"
    part.parent.mkdir(exist_ok=True)
    path.parent.mkdir(parents=True, exist_ok=True)
    x = np.clip(np.nan_to_num(x), -1, 1)
    channels = 1 if x.ndim == 1 else 2
    dither = (rng("dither").random(x.shape) - rng("dither2").random(x.shape)) / 32768
    data = np.clip(np.round((x + dither) * 32767), -32768, 32767).astype("<i2")
    if x.ndim == 1:
        data[0] = 0 if abs(x[0]) < 1e-4 else data[0]
        data[-1] = 0 if abs(x[-1]) < 1e-4 else data[-1]
    cmd = ["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", str(channels), "-i", "-", "-map_metadata", "-1",
           "-fflags", "+bitexact", "-flags:a", "+bitexact"]
    if name.endswith(".ogg"):
        cmd += ["-c:a", "libvorbis", "-q:a", str(quality)]
    elif name.endswith(".mp3"):
        cmd += ["-c:a", "libmp3lame", "-q:a", str(quality)]
    subprocess.run(cmd + [str(part)], input=data.tobytes(), check=True)
    os.replace(part, path)
    return path


def twice(x):
    """Mono as the game plays it: at full level in both ears."""
    return np.stack([x, x], 1) if x.ndim == 1 else x


def read(path):
    """Any sound file as stereo, a mono file in both ears."""
    head = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=channels", "-of", "csv=p=0", str(path)], capture_output=True, text=True, check=True).stdout
    channels = int(head.strip().split(",")[0])
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-f", "f32le", "-ar", str(SR), "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(raw, "<f4").reshape(-1, channels).astype(float)
    return twice(x[:, 0]) if channels == 1 else x
