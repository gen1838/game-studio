"""Measures what the ear cannot be asked here: levels, clicks, seams, notes, and whether the whistle and the bells stay audible.

    make.py check                 every file, the notes of the bells, the whistle against everything else
    make.py check whistle         one part: files, tuning, whistle, call, speed or reef
    make.py check <folder>        a recording of the running game, made with listen/ (see there)"""
import json
import sys
from pathlib import Path

import notes
from synth import *

MIX = json.loads((HERE.parent / "mix.json").read_text())
WHISTLE = (1900, 3600)
BANDS = [2349 * 2 ** (i / 3) for i in range(-2, 3)]


def bands(x, centres, width=1 / 3):
    """Power in each band, in dB."""
    x = x if x.ndim == 2 else x[:, None]
    n = easy(max(len(x), SR // 2))
    s = np.sum(np.abs(np.fft.rfft(x * np.hanning(len(x))[:, None], n, axis=0)) ** 2, 1) / len(x) / n
    f = np.fft.rfftfreq(n, 1 / SR)
    return np.array([10 * np.log10(np.sum(s[(f >= c * 2 ** (-width / 2)) & (f < c * 2 ** (width / 2))]) + 1e-15) for c in centres])


def pitch(x, near):
    """The strongest tone within a semitone and a half of `near`, by a fine spectrum."""
    x = x.mean(1)
    n = 2 ** 20
    s = np.abs(np.fft.rfft(x * np.hanning(len(x)), n))
    f = np.fft.rfftfreq(n, 1 / SR)
    ok = (f > near * 2 ** (-1.5 / 12)) & (f < near * 2 ** (1.5 / 12))
    return f[ok][np.argmax(s[ok])]


def cents(a, b):
    return 1200 * np.log2(a / b)


def seam(x):
    """Plays the end into the beginning. How much bigger is the jump there than the usual jumps (99.9%)? Under 1 is no click."""
    j = np.abs(np.diff(np.concatenate([x[-2000:], x[:2000]]), axis=0)).max(1)
    usual = np.quantile(np.abs(np.diff(x, axis=0)).max(1), 0.999)
    edge = shape(np.concatenate([x[-8192:], x[:8192]]), high(5000, 4))
    e = np.sqrt(np.mean(edge[8192 - 60:8192 + 60] ** 2))
    whole = shape(x[: 2 ** 19], high(5000, 4))
    around = np.sqrt(np.mean(whole[: len(whole) // 120 * 120].reshape(-1, 120 * 2) ** 2, 1))
    return j[1999] / usual, e / max(np.quantile(around, 0.999), db(-66))


def files():
    bad = []
    total = 0
    loops = {f for m in MIX["music"].values() if isinstance(m, dict) for f in m["files"]} | {"wind_calm.ogg", "wind_level.ogg", "wind_fast.ogg", "flutter.ogg", "luff.ogg", "air_warm.ogg", "air_sinking.ogg", "kite_rush.ogg", "harbour_air.ogg", "gears.ogg"}
    loops |= {m["file"] for m in MIX["machines"]["islands"].values()}
    used = {f for c in MIX["cues"].values() for f in c["files"]} | loops
    print("file                         sec   LUFS   peak  seam jump/noise")
    for path in sorted(FILES.glob("*.*")):
        if path.suffix not in (".wav", ".ogg"):
            continue
        x = read(path)
        total += path.stat().st_size
        note = ""
        if peak(x) > -0.8:
            bad.append(f"{path.name}: peak {peak(x):.1f} dB")
        if path.name in loops:
            a, b = seam(x)
            note = f"{a:5.2f} {b:5.2f}"
            if a > 1.5 or b > 1.5:
                bad.append(f"{path.name}: seam {a:.2f} {b:.2f}")
        else:
            # An OGG may start up to 0.02 early into a bell's own stroke, which hides it.
            if np.abs(x[0]).max() > (0.02 if path.suffix == ".ogg" else 0.004) or np.abs(x[-1]).max() > 0.004:
                bad.append(f"{path.name}: does not start and end in silence")
            grows = ("bolt_pass", "cloud_", "machine_stops")  # come nearer first, on purpose
            if np.argmax(np.abs(x).max(1) > 0.02) > secs(0.05) and not path.name.startswith(grows):
                bad.append(f"{path.name}: starts late")
            if path.name not in used and not path.name.startswith(("bell_", "pilot_", "theme_bell_", "harbour_", "reef_", "speaker_")):
                bad.append(f"{path.name}: no cue uses it")
        print(f"{path.name:26} {len(x) / SR:6.2f} {(loudness if path.name in loops else momentary)(x):6.1f} {peak(x):6.1f}  {note}")
    for f in used:
        if not (FILES / f).exists():
            bad.append(f"{f}: missing")
    print(f"total {total / 1e6:.1f} MB")
    return bad


def tuning():
    bad = []
    print("\nbell                     note    wanted Hz  measured  cents")
    wanted = [(f"theme_bell_{i + 1}", n) for i, n in enumerate(notes.THEME)] + [(f"pilot_{k}", v[0]) for k, v in notes.PILOTS.items()] + [(f"harbour_{k}", v) for k, v in notes.HARBOURS.items()] + [("bell_great", notes.GREAT)]
    for name, note in wanted:
        got = pitch(read(FILES / f"{name}.ogg"), hz(note))
        off = cents(got, hz(note))
        print(f"{name:24} {note:4} {hz(note):10.1f} {got:9.1f} {off:6.1f}")
        if abs(off) > 6:
            bad.append(f"{name}: {off:.1f} cents off")
    x = read(FILES / "bell_false.ogg")
    first, second = (pitch(x[secs(a):secs(b)], hz(notes.FALSE[0])) for a, b in ((0, 0.40), (1.2, 2.6)))
    print(f"false bell: starts {cents(first, hz(notes.FALSE[0])):+.0f} cents, ends {cents(second, hz(notes.FALSE[0])):+.0f} cents")
    if not -80 < cents(second, first) < -45:
        bad.append("false bell: the lie is not where it should be")
    return bad


def whistle():
    """How much of the strongest whistle band does each sound carry, at the level it has in the game?"""
    bad = []
    w = read(FILES / "whistle_behind.wav") * db(MIX["cues"]["whistle_behind"]["db"])
    level_w = bands(w[secs(.2):secs(.6)], BANDS)
    top = int(np.argmax(level_w))
    print(f"\nwhistle: strongest third-octave {BANDS[top]:.0f} Hz at {level_w[top]:.1f} dB. Others in that band, loudest 0.4 s, before any ducking (volume settings at their defaults):")
    rows = []
    volume = {"Music": .8, "Wind": .8, "Air": .8, "Kites": .8, "Voices": .8}
    plays = [(f, c["db"], c["bus"]) for n, c in MIX["cues"].items() if "whistle" not in n for f in c["files"]]
    plays += [(f, m["db"], "Music") for m in MIX["music"].values() if isinstance(m, dict) for f in m["files"]]
    plays += [(f"wind_{k}.ogg", MIX["air"][k]["db"], "Air") for k in ("calm", "level", "fast")] + [(f, MIX["air"][k]["db"], b) for k, f, b in (("flutter", "flutter.ogg", "Kites"), ("luff", "luff.ogg", "Kites"), ("warm", "air_warm.ogg", "Air"), ("sinking", "air_sinking.ogg", "Air"))] + [ ("kite_rush.ogg", MIX["air"]["rush"]["db"], "Kites")]
    plays += [(m["file"], MIX["machines"]["db"], "Air") for m in MIX["machines"]["islands"].values()] + [("gears.ogg", MIX["machines"]["gears_db"], "Air")]
    plays += [(f"pilot_{k}.ogg", MIX["bells"]["db"], "Bells") for k in notes.PILOTS] + [("bell_great.ogg", MIX["bells"]["db"] + 2, "Bells")]
    for f, gain, bus in plays:
        x = read(FILES / f) * db(gain) * volume.get(bus, 1.0)
        step = secs(0.4) if len(x) < SR * 20 else secs(1.6)
        rows.append((max(bands(x[i:i + secs(0.4)], [BANDS[top]])[0] for i in range(0, max(1, len(x) - step + 1), step)) - level_w[top], f))
    for d, f in sorted(rows, reverse=True)[:12]:
        print(f"  {f:24} {d:6.1f} dB")
    print("  steam and machines, the nearest: %.1f dB (%s)" % max((d, f) for d, f in rows if f.startswith(("steam", "machine", "gears", "tally"))))
    for d, f in rows:
        if d > -6:
            bad.append(f"{f}: only {-d:.1f} dB below the whistle in its own band")
    left, right = read(FILES / "whistle_left.wav").T
    lag = np.argmax(np.correlate(right[4000:14000], left[4000:14000], "full")[9999 - 60:9999 + 61]) - 60
    print(f"  left whistle: left ear {20 * np.log10(np.std(left) / np.std(right)):.1f} dB louder, right ear {lag / SR * 1000:.2f} ms later")
    low_bell = ("ilka", "maud")  # the lowest pilots' bells lie nearest to breath and machines
    for who in low_bell:
        b = read(FILES / f"pilot_{who}.ogg") * db(MIX["bells"]["db"] - 14.6)  # as heard from 400 m
        f0 = [hz(notes.PILOTS[who][0]) * k for k in (1, 2, 3)]
        lb = bands(b[: secs(.4)], f0)
        far = []
        for f, gain in [(m["file"], MIX["machines"]["db"]) for m in MIX["machines"]["islands"].values()] + [(f, MIX["cues"][c]["db"]) for c in ("steam", "steam_valve", "machine_stops") for f in MIX["cues"][c]["files"]] + [(f"air_{k}.ogg", MIX["air"][k]["db"]) for k in ("warm", "sinking")]:
            x = read(FILES / f) * db(gain + MIX["ducks"]["bell"]["Air"]) * .8
            clear_by = min(np.max(lb - bands(x[i:i + secs(.4)], f0)) for i in range(0, len(x) - secs(.4), secs(.4)))
            far.append((clear_by, f))
        d, f = min(far)
        print(f"  {who}'s bell from 400 m, with a machine 25 m away or moving air: at least {d:.1f} dB clear in one of its three lowest tones ({f})")
        if d < 6:
            bad.append(f"{f}: covers {who}'s bell")
    return bad


def call():
    """A friend's two notes: against the winds at her usual places, and side by side with the attack whistle."""
    bad = []
    cue = MIX["cues"]["got_him"]
    x = read(FILES / "got_him.wav")
    centres = [hz("D6"), hz("F#6")]
    print("\na friend's call, dB above each wind at its loudest, in the band of its clearer note:")
    for far in (25, 100, 200):
        heard = bands(x * db(cue["db"] - 24 * far / 500), centres)
        clear = {k: float(np.max(heard - bands(read(FILES / f"wind_{k}.ogg") * db(MIX["air"][k]["db"]), centres))) for k in ("calm", "level", "fast")}
        print(f"  {far:3} m: " + ", ".join(f"{k} {d:.1f}" for k, d in clear.items()))
        bad += [f"got_him: only {d:.1f} dB above wind_{k} at {far} m" for k, d in clear.items() if d < 6]
    for name, slow in (("got_him", 1), ("whistle_behind", 1), ("whistle_other", MIX["cues"]["whistle_other"]["pitch"])):
        y = read(FILES / MIX["cues"][name]["files"][0])
        hop = secs(0.005)
        env = np.array([np.sqrt(np.mean(y[i:i + hop] ** 2)) for i in range(0, len(y) - hop, hop)])
        parts = [(a * hop, b * hop) for a, b in runs(env > env.max() * 0.2) if b - a > 4]
        tones = []
        for a, b in parts:
            s = np.abs(np.fft.rfft(y[a:b].mean(1) * np.hanning(b - a), 2 ** 18))
            tones.append(np.argmax(s) * SR / 2 ** 18 * slow)
        print(f"  {name:15} " + ", then ".join(f"{(b - a) / SR / slow:.2f} s at {f:.0f} Hz" for (a, b), f in zip(parts, tones)))
        if name == "got_him" and (len(parts) != 2 or tones[0] <= tones[1] or max(tones) > WHISTLE[0] * 0.85 or max(b - a for a, b in parts) > secs(0.15)):
            bad.append("got_him: not two short falling notes below the whistle")
    return bad


def flying(speed, lift=0.0, long=16):
    """What one hears of speed and air, as sound.gd blends it: (all winds, both flutters, moving air)."""
    air = MIX["air"]
    loop = lambda f: np.resize(read(FILES / f), (secs(long), 2)) * .8
    on = lambda points, at: np.interp(at, *zip(*points))
    winds = sum(loop(f"wind_{k}.ogg") * db(air[k]["db"]) * np.sin(on(air[k]["speeds"], speed) * np.pi / 2) for k in ("calm", "level", "fast"))
    cloth = sum(loop(f"{k}.ogg") * db(air[k]["db"]) * on(air[k]["speeds"], speed) for k in ("luff", "flutter"))
    moving = loop("air_warm.ogg") * db(air["warm"]["db"]) * on(air["warm"]["lifts"], lift) + loop("air_sinking.ogg") * db(air["sinking"]["db"]) * on(air["sinking"]["lifts"], -lift)
    return winds, cloth, moving


def drift(x):
    """Octaves a second by which the sound moves up (above 0) or down: how far must its spectrum be pushed to fit
    the one 0.4 seconds later?"""
    x = x.mean(1)
    size, hop, fine = secs(0.2), secs(0.1), 24
    at = 120 * 2 ** (np.arange(0, 3.5, 1 / fine)) * size / SR
    s = np.array([np.interp(at, np.arange(size // 2 + 1), np.abs(np.fft.rfft(x[i:i + size] * np.hanning(size)))) for i in range(0, len(x) - size, hop)])
    s = np.apply_along_axis(lambda v: np.convolve(v, np.hanning(9) / 4, "same"), 1, s)
    s = s - s.mean(0)
    fit = [np.mean(s[:-4, max(0, -k):len(at) - max(0, k)] * s[4:, max(0, k):len(at) - max(0, -k)]) for k in range(-fine, fine + 1)]
    return (int(np.argmax(fit)) - fine) / fine / 0.4


def speed():
    """Can closed eyes tell fast, slow and very slow, and warm air from sinking air?"""
    bad = []
    lufs = {}
    print("\nspeed   wind  cloth  LUFS")
    for v in (14, 16, 20, 24, 28, 34, 45, 58):
        winds, cloth, _ = flying(v)
        lufs[v] = loudness(winds), loudness(cloth) if np.any(cloth) else -99.0
        print(f"  {v:3}  {lufs[v][0]:6.1f} {lufs[v][1]:6.1f}")
    order = [lufs[v][0] for v in (14, 20, 28, 34, 45, 58)]
    if any(b - a < 1 for a, b in zip(order, order[1:])) or order[-1] - order[1] < 8:
        bad.append("speed: the wind does not grow with it")
    if not -8 < lufs[20][1] - lufs[20][0] < 3:
        bad.append(f"speed: at 20 m/s the flutter should be light, and is {lufs[20][1] - lufs[20][0]:+.1f} dB against the wind")
    if lufs[14][1] - lufs[20][1] < 6 or lufs[34][1] > -60:
        bad.append("speed: near the lowest speed the flutter is not clear, or it does not stop")
    # Flaps are short: their loudest tenths of a second against the open flying music and the wind together.
    fly = MIX["music"]["fly"]
    music = np.resize(read(FILES / fly["files"][0])[secs(30):], (secs(16), 2)) * db(fly["db"]) * .8
    tenth, centres = secs(0.1), [250, 400, 630, 1000]
    for v, need in ((20, 3), (16, 9)):
        winds, cloth, _ = flying(v)
        a, b = (np.array([bands(x[i:i + tenth], centres) for i in range(0, len(x) - tenth, tenth)]) for x in (cloth, winds + music))
        clear = np.max(a - b, 1)
        share = float(np.mean(clear > need))
        print(f"  flutter at {v} m/s over wind and music: {np.quantile(clear, .9):.1f} dB clear in its louder flaps; {share:.0%} of the time over {need} dB")
        if np.quantile(clear, .9) < need:
            bad.append(f"flutter at {v} m/s: covered by the music")
    for name, lift, way in (("warm air, 8 up", 8, 1), ("weak warm air, 4 up", 4, 1), ("sinking air, 6 down", -6, -1)):
        for v in (20, 34):
            winds, cloth, moving = flying(v, lift)
            clear = float(np.max(bands(moving, [200, 280, 400, 560, 800]) - bands(winds + cloth, [200, 280, 400, 560, 800])))
            print(f"  {name:20} at {v} m/s: {loudness(moving):6.1f} LUFS, {clear:5.1f} dB clear in its best band")
            if clear < 3:
                bad.append(f"{name} at {v} m/s: only {clear:.1f} dB clear")
        d = drift(read(FILES / ("air_warm.ogg" if way > 0 else "air_sinking.ogg")))
        print(f"  {'':20} drifts {d:+.2f} octaves a second")
        if d * way < 0.1:
            bad.append(f"{name}: does not move the right way")
    return bad


def says(x, f0):
    """When a bell is struck: jumps of 5 dB or more in the sound from its third tone upwards, against the 60 ms before."""
    x = shape(x if x.ndim == 1 else x.mean(1), band(f0 * 4, 2.2))
    hop = secs(0.01)
    level = 10 * np.log10(np.convolve([np.mean(x[i:i + hop] ** 2) for i in range(0, len(x) - hop, hop)], np.ones(3) / 3, "same") + 1e-9)
    level = np.concatenate([[-90.0] * 8, level])
    jump = np.array([level[i] - level[i - 6:i - 1].max() for i in range(8, len(level))])
    found = []
    for i in np.flatnonzero((jump > 5) & (level[8:] > level.max() - 25)):
        if not found or i * 0.01 - found[-1] > 0.15:
            found.append(float(i * 0.01))
    return found


def reef():
    """Is a whole bell clearly whole, and a cracked one clearly cracked, near, far, both at once, and with one ear?"""
    bad = []
    clean, rough = ({w: read(FILES / f"reef_{kind}_{w}.ogg").mean(1) for w in notes.REEF} for kind in ("whole", "cracked"))
    print("\nreef bells      strokes at        20 dB softer after   two loudest tones near the note")
    for kind, bells in (("whole", clean), ("cracked", rough)):
        for w, x in bells.items():
            f0 = hz(notes.REEF[w])
            last = x[secs(notes.REEF_TWICE if kind == "cracked" else 0):]
            hop = secs(0.05)
            env = np.array([20 * np.log10(np.std(last[i:i + hop]) + 1e-9) for i in range(0, len(last) - hop, hop)])
            falls = float(np.argmax(env < env[0] - 20) * 0.05) if np.any(env < env[0] - 20) else len(last) / SR
            cut = last[secs(.02):secs(1.2)]
            n = 2 ** 19
            s = np.abs(np.fft.rfft(cut * np.hanning(len(cut)), n))
            f = np.fft.rfftfreq(n, 1 / SR)
            peaks = [i for i in np.flatnonzero((f > f0 * .93) & (f < f0 * 1.07)) if s[i] == s[max(0, i - 30):i + 30].max()]
            tones = sorted(f[i] for i in sorted(peaks, key=lambda i: -s[i])[:2] if s[i] > s[peaks].max() * .2)
            struck = says(x, f0)
            print(f"  {kind:8}{w:5} {str([round(a, 2) for a in struck]):18} {falls:5.2f} s   " + ", ".join(f"{a:.1f} Hz" for a in tones) + (f": {tones[1] - tones[0]:.0f} beats a second" if len(tones) == 2 else ""))
            if len(struck) != (2 if kind == "cracked" else 1):
                bad.append(f"reef {kind} {w}: {len(struck)} strokes")
            if (falls < 1) != (kind == "cracked"):
                bad.append(f"reef {kind} {w}: dies after {falls:.2f} s")
    # Both of a pair at the same moment: only the second stroke of the cracked one stands alone.
    for w, other in (("low", "high"), ("high", "low")):
        both = clean[other].copy()
        both[:len(rough[w])] += rough[w]
        at = secs(notes.REEF_TWICE)
        centres = [hz(notes.REEF[w]) * k for k in (1, 2, 3, 4.17, 5.43)]
        before, after = bands(both[at - secs(.12):at - secs(.01)], centres), bands(both[at:at + secs(.11)], centres)
        print(f"  cracked {w} and whole {other} together: the second stroke lifts its bands by {', '.join(f'{d:.0f}' for d in after - before)} dB")
        if np.sum(after - before > 6) < 2:
            bad.append(f"reef: the second stroke of the cracked {w} drowns in the whole one")
    return bad


def runs(mask):
    edges = np.flatnonzero(np.diff(np.concatenate([[0], mask.astype(int), [0]])))
    return list(zip(edges[::2], edges[1::2]))


def engine(folder):
    """The game's own buses, recorded while it ran."""
    bad = []
    tracks = {b: read(Path(folder) / f"{b}.wav") for b in ("Master", "Warning", "Bells", "Music", "Air", "Kites")}
    n = min(map(len, tracks.values()))
    faders = {"Master": 1, "Warning": 1, "Bells": 1, "Music": .8, "Air": .8, "Kites": .8}
    tracks = {b: x[:n] * faders[b] for b, x in tracks.items()}
    print(f"\nengine recording {n / SR:.0f} s: loudness {loudness(tracks['Master']):.1f} LUFS before the owner's master volume, peak {peak(tracks['Master']):.1f} dB")
    hop = secs(0.05)
    for name, floor, need in (("Warning", 0.004, 6), ("Bells", 0.0008, 6)):
        env = np.array([np.abs(tracks[name][i:i + hop]).max() for i in range(0, n - hop, hop)])
        quiet = np.convolve(env > floor, np.ones(5 if name == "Warning" else 9), "same") > 0
        for a, b in runs(quiet):
            a, b = a * hop, min(b * hop, a * hop + secs(0.75))
            rest = sum(tracks[k] for k in tracks if k not in ("Master", name))
            centres = BANDS if name == "Warning" else [hz("A3") * 2 ** (i / 3) for i in range(0, 15)]
            s, r = bands(tracks[name][a:b], centres), bands(rest[a:b], centres)
            best = int(np.argmax(s - r)) if name == "Bells" else int(np.argmax(s))
            print(f"  {name:8} at {a / SR:5.1f} s: {s[best] - r[best]:5.1f} dB above everything else in the band at {centres[best]:.0f} Hz; {momentary(tracks[name][a:b]):.1f} against {momentary(rest[a:b]):.1f} LUFS")
            if s[best] - r[best] < need:
                bad.append(f"{name} at {a / SR:.1f} s: only {s[best] - r[best]:.1f} dB clear")
    return bad


def picture(x, path, title=""):
    """A spectrogram: time to the right, 60 Hz to 16 kHz upwards in even octaves, 80 dB from black to white."""
    from PIL import Image, ImageDraw
    x = x.mean(1) if x.ndim == 2 else x
    size, wide, tall = 2048, 1200, 420
    starts = np.linspace(0, max(1, len(x) - size), wide).astype(int)
    s = np.abs(np.fft.rfft(np.stack([np.pad(x[a:a + size], (0, max(0, size - len(x[a:a + size])))) for a in starts]) * np.hanning(size), axis=1))
    at = np.clip((60 * (16000 / 60) ** np.linspace(1, 0, tall) / SR * size), 1, size // 2 - 1)
    lo = at.astype(int)
    img = s[:, lo] * (1 - (at - lo)) + s[:, lo + 1] * (at - lo)
    d = np.clip((20 * np.log10(img.T + 1e-9) - 20 * np.log10(s.max() + 1e-9) + 80) / 80, 0, 1)
    pic = Image.fromarray((np.stack([d ** 1.2, d ** 1.6, 0.25 + 0.5 * d], 2) * 255 * (d[..., None] > 0)).astype("uint8"))
    ink = ImageDraw.Draw(pic)
    for f in (100, 250, 500, 1000, 1900, 3600, 8000):
        y = int(tall * (1 - np.log(f / 60) / np.log(16000 / 60)))
        ink.line([(0, y), (wide, y)], fill=(90, 160, 90) if f not in WHISTLE else (230, 90, 60))
        ink.text((3, y - 11), str(f), fill=(200, 220, 200))
    ink.text((60, 4), title + f"  {len(x) / SR:.1f} s", fill=(255, 255, 255))
    pic.save(path)


def main():
    what = sys.argv[2] if len(sys.argv) > 2 else ""
    parts = {"files": files, "tuning": tuning, "whistle": whistle, "call": call, "speed": speed, "reef": reef}
    bad = []
    if what in parts:
        bad = parts[what]()
    elif what:
        bad = engine(what)
    else:
        for part in parts.values():
            bad += part()
    print("\n" + ("Everything measured is within its limits. A person must still listen." if not bad else "TO LOOK AT:\n  " + "\n  ".join(bad)))
    return 1 if bad else 0
