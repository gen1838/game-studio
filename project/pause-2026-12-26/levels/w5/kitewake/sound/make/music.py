"""The music. One tune, seven settings, no computer-like surfaces: gut strings, a reed pipe, bells, a hand drum.
Time is counted in eighths, six to a bar. Every loop's last echo rings into its first note."""
import json
import os

import notes
from synth import *

MASTER = -20.0  # Loudness of every finished piece; for layers, of all layers together. See mix.json for the game.

CALL = [(at, long, note) for (at, long), note in zip(notes.THEME_TIME, notes.THEME)]
SECOND = CALL[:5] + [(18, 6, "E5")]
THIRD = [(0, 4, "A5"), (4, 2, "B5"), (6, 6, "F#5"), (12, 2, "E5"), (14, 4, "D5"), (18, 6, "B4")]
HOME = CALL[:3] + [(12, 2, "B4"), (14, 4, "E5"), (18, 6, "D5")]
TUNE = [CALL, SECOND, THIRD, HOME]

CHORDS = {
    "D": ("D3", "A3", "D4", "F#4", "A4"), "G": ("G2", "D3", "G3", "B3", "D4"), "Bm": ("B2", "F#3", "B3", "D4", "F#4"),
    "A": ("A2", "E3", "A3", "C#4", "E4"), "Em": ("E3", "B3", "E4", "G4", "B4"), "F#m": ("F#3", "C#4", "F#4", "A4", "C#5"),
    "As": ("A2", "E3", "A3", "D4", "E4"),
}
OPEN = ["D", "D", "G", "D", "Bm", "Bm", "G", "A"]
UNDER = ["D", "As", "G", "D", "D", "F#m", "G", "A", "Bm", "D", "Em", "G", "D", "Bm", "As", "D"]  # sixteen bars, under the whole tune


def shift(note, octaves):
    return note[:-1] + str(int(note[-1]) + octaves)


class Piece(Loop):
    def __init__(self, name, bars, eighths_a_minute):
        super().__init__(name, bars * 6, eighths_a_minute)
        self.eighth = self.beat / SR
        self.turn = 0

    def pluck(self, bar, at, note, gain, where=0.0, soft=0.5, body="lute", length=2.6, human=0.007):
        self.turn += 1
        gain *= self.r.uniform(0.86, 1.08)
        self.add(pluck(note, length, soft, self.turn % 3, body), bar * 6 + at, gain, where, human)

    def tune(self, bar, phrase, gain, how="reed", where=0.0, octave=0, soft=0.5):
        for at, long, note in phrase:
            note = shift(note, octave)
            if how == "reed":
                self.add(reed(note, round(long * self.eighth * 0.94, 3), soft, len(note) + octave), bar * 6 + at, gain, where, 0.010)
            elif how == "bells":
                self.add(bell(note, 4.5, 4.2, HAND, 0.72, 0.6, "mother"), bar * 6 + at, gain, where, 0.010)
            else:
                self.pluck(bar, at, note, gain, where, soft, how, 3.2)

    def chords(self, bar, names, pattern, gain, where=0.0, soft=0.5, body="lute", length=2.4):
        """pattern: (eighth, string of the chord, strength)."""
        for i, name in enumerate(names):
            for at, string, strength in pattern:
                self.pluck(bar + i, at, CHORDS[name][string], gain * strength, where, soft, body, length)

    def bass(self, bar, names, hits, gain):
        for i, name in enumerate(names):
            root = CHORDS[name][0]
            root = shift(root, -1) if name in ("D", "Em", "F#m") else root
            for at, strength in hits:
                self.pluck(bar + i, at, root, gain * strength, 0.0, 0.65, "bass", 2.8)

    def hand(self, bar, bars, pattern, gain, where=0.15):
        for b in range(bars):
            for at, kind, strength in pattern:
                self.turn += 1
                self.add(drum(kind, self.turn % 4), (bar + b) * 6 + at, gain * strength * self.r.uniform(0.82, 1.08), where, 0.006)

    def hold(self, bar, bars, note, gain, where=0.0, bright=480):
        self.add(drone(note, round(bars * 6 * self.eighth, 2), 0, bright), bar * 6, gain, where, 0)


ROLL = [(0, 0, 1), (1, 2, .55), (2, 3, .62), (3, 1, .8), (4, 3, .55), (5, 4, .6)]
WALTZ = [(0, 0, .9), (2, 2, .45), (2, 3, .4), (4, 2, .38), (4, 4, .36)]
SPARSE = [(0, 0, 1), (2, 1, .6), (3, 2, .55), (4, 3, .7)]


def title():
    p = Piece("title", 32, 150)
    p.chords(0, ["D", "D", "G", "D"], SPARSE, .34, -.25, .7, "harp", 3.4)
    p.chords(4, UNDER, SPARSE, .26, -.3, .75, "lute", 3.0)
    for i in range(3):
        p.tune(4 + 4 * i, TUNE[i], .52, "harp", .12, 0, .45)
    p.tune(16, HOME, .24, "reed", .2, 0, .7)
    p.tune(16, HOME, .40, "harp", .12, 0, .5)
    p.hold(12, 8, "D3", .09, -.1)
    p.chords(20, ["Bm", "G", "Em", "A"], SPARSE, .30, -.25, .7, "harp", 3.4)
    p.tune(24, CALL, .20, "bells", .25)
    p.hold(24, 6, "D3", .10, .1)
    p.chords(24, ["D", "As", "G", "D"], [(0, 0, 1), (3, 2, .5)], .28, -.25, .75, "harp", 3.4)
    p.chords(28, ["D", "G", "As"], [(0, 0, 1), (2, 2, .5), (4, 3, .45)], .24, -.25, .8, "harp", 3.4)
    return {"title": p.finish(2.4, .42)}


def harbour():
    p = Piece("harbour", 48, 206)
    road = ["D", "D", "G", "D", "Bm", "G", "A", "D"]
    for part in range(6):
        p.chords(part * 8, road, WALTZ, .30 if part != 3 else .22, -.25, .7)
    p.bass(0, road * 2, [(0, 1)], .30)
    p.bass(24, road * 3, [(0, 1)], .28)
    p.hand(16, 28, [(0, "low", .55), (2, "tap", .20), (4, "tap", .28), (5, "tap", .10)], .22)
    p.tune(8, [(0, 4, "D5"), (4, 2, "E5"), (6, 6, "F#5"), (18, 6, "A4")], .22, "harp", .3, 0, .6)
    p.tune(16, CALL, .30, "harp", .28, -1, .5)
    p.tune(20, SECOND, .28, "harp", .28, -1, .5)
    p.tune(32, THIRD, .17, "reed", .25, -1, .8)
    p.tune(36, HOME, .17, "reed", .25, -1, .8)
    p.tune(44, [(0, 4, "F#5"), (4, 2, "E5"), (6, 12, "D5")], .20, "harp", .3, 0, .7)
    return {"harbour": p.finish(1.3, .28)}


def fly():
    p = Piece("fly", 64, 276)
    for part in range(8):
        soft = .75 if part == 5 else .5
        p.chords(part * 8, OPEN, ROLL if part != 5 else SPARSE, (.30, .28, .30, .27, .27, .24, .28, .30)[part], -.3, soft)
        if part != 5:
            p.bass(part * 8, OPEN, [(0, 1), (3, .5)] if part % 2 else [(0, 1)], .34)
            p.hand(part * 8, 8, [(0, "low", .8), (3, "low", .35), (2, "tap", .3), (5, "tap", .4)], .20 if part in (0, 7) else .26)
    p.tune(8, CALL, .27, "reed", .22, 0, .55)
    p.tune(12, SECOND, .27, "reed", .22, 0, .55)
    for b in range(16, 24):  # a second string answers from the other side
        for at, string, s in ((1, 4, .8), (3, 3, .6), (4, 4, .7)):
            p.pluck(b, at, CHORDS[OPEN[b % 8]][string], .20 * s, .45, .45)
    p.tune(24, CALL, .42, "harp", .3, 0, .35)
    p.tune(28, SECOND, .42, "harp", .3, 0, .35)
    p.tune(32, THIRD, .27, "reed", .22, 0, .5)
    p.tune(36, SECOND, .27, "reed", .22, 0, .5)
    p.tune(32, THIRD, .26, "harp", -.1, 0, .5)
    p.hold(32, 7, "D3", .08)
    p.hold(41, 6, "D3", .10)
    p.tune(48, CALL, .34, "harp", .25, -1, .4)
    p.tune(52, HOME, .34, "harp", .25, -1, .4)
    return {"fly": p.finish(1.5, .26)}


def fight():
    road = ["Bm", "Bm", "G", "A", "Bm", "Bm", "Em", "F#m"]
    pulse = Piece("fight1", 48, 378)
    for part in range(6):
        pulse.bass(part * 8, road, [(0, 1), (3, .7)], .44)
        pulse.chords(part * 8, road, [(0, 1, .7), (2, 2, .5), (3, 1, .65), (5, 3, .55)], .27, -.3, .55, "lute", 1.4)
        pulse.hand(part * 8, 8, [(0, "low", .9), (3, "low", .45)], .34, 0)
    drive = Piece("fight2", 48, 378)
    for part in range(6):
        drive.hand(part * 8, 7, [(0, "low", .9), (1, "tap", .30), (2, "tap", .5), (3, "low", .55), (4, "tap", .35), (5, "tap", .62)], .36, .2)
        drive.hand(part * 8 + 7, 1, [(0, "low", 1), (1, "low", .6), (2, "tap", .7), (3, "low", .9), (4, "low", .7), (5, "low", .8)], .36, .2)
        drive.chords(part * 8, road, [(0, 4, .8), (1, 3, .5), (2, 4, .65), (3, 2, .7), (4, 3, .5), (5, 4, .6)], .22, .4, .3, "lute", 1.0)
    top = Piece("fight3", 48, 378)
    for i, phrase in enumerate(TUNE * 3):
        top.tune(i * 4, phrase, .30, "reed", .12, 0, .35)
        top.tune(i * 4, phrase, .30, "harp", -.2, -1, .25)
        top.hold(i * 4, 3.6, ("B2", "B2", "G2", "D3")[i % 4], .16, 0, 620)
    layers = {"fight_1": pulse, "fight_2": drive, "fight_3": top}
    return {k: v.finish(.9, .2, 2600, 7) for k, v in layers.items()}


def cloud():
    p = Piece("cloud", 11, 60)  # one beat a second; no bells here, because in cloud a bell is information
    for at, long, note, gain in ((0, 15, "D2", .30), (20, 16, "A2", .22), (42, 15, "D2", .28), (52, 8, "F#3", .06)):
        p.add(drone(note, long, 1, 300, 5, 6), at, gain, 0, 0)
    for at, note, long, where in ((13, "A4", 5, -.3), (38, "E4", 6, .35)):
        p.add(reed(note, long, 1.0, 3, 1.4, 2.2), at, .05, where, 0)
    for at, note, where in ((8, "D4", .3), (9.6, "A3", -.2), (31, "B3", -.4), (55, "E4", .1)):
        p.add(pluck(note, 4.0, .9, 1, "harp"), at, .09, where, 0)
    return {"cloud": p.finish(5, .9, 1700)}


def fall():
    p = Piece("fall", 24, 118)
    down = CALL[:3]  # the dive, without the climb
    p.tune(0, [(0, 4, "F#5"), (4, 2, "E5"), (6, 9, "A4")], .30, "reed", 0, 0, .85)
    p.tune(5, [(0, 4, "F#5"), (4, 2, "E5"), (6, 8, "A4")], .22, "reed", 0, 0, .95)
    p.hold(5, 5, "B2", .09)
    p.tune(9, [(0, 2, "B4"), (2, 5, "D5"), (8, 8, "B4")], .24, "reed", 0, 0, .9)
    p.hold(10.5, 4, "G2", .08)
    p.tune(14, [(0, 5, "F#4"), (5, 2, "E4"), (8, 7, "A3")], .22, "reed", 0, 0, .95)
    p.hold(15, 5, "B2", .08)
    p.tune(18, [(0, 3, "A4"), (3, 2, "B4"), (5, 9, "D5")], .20, "reed", 0, 0, .95)
    for bar, note in ((3, "B2"), (8, "F#3"), (13, "G3"), (17, "D3"), (21, "B2"), (22, "F#3")):
        p.pluck(bar, 0, note, .20, -.2, .9, "harp", 4.0)
    assert down
    return {"fall": p.finish(3.2, .6, 2200)}


def crossing():
    road = ["D", "D", "G", "D", "Bm", "Bm", "G", "A", "D", "D", "G", "D", "Em", "G", "As", "D"]
    names = [f"crossing_{i}" for i in (1, 2, 3, 4)]
    heart, low_, high_, breath = (Piece(n, 32, 132) for n in names)
    heart.hand(0, 32, [(0, "low", 1), (1, "low", .42), (3, "brush", .16)], .62, 0)
    for bar in range(0, 32, 8):
        heart.hold(bar, 7.4, "D2", .20, 0, 620)
        heart.hold(bar, 7.4, "A2", .18, .2, 620)
    low_.bass(0, road * 2, [(0, 1)], .46)
    low_.chords(0, road * 2, [(2, 1, .6), (3, 2, .75), (5, 1, .5)], .44, -.3, .65, "lute", 3.0)
    high_.chords(0, road * 2, [(0, 2, .7), (1, 3, .6), (2, 4, .7), (3, 3, .6), (4, 4, .75), (5, 3, .5)], .30, .35, .55, "harp", 3.0)
    high_.hand(0, 32, [(2, "tap", .3), (4, "tap", .4), (5, "tap", .25)], .16, .4)
    # The reeds sing under the tune, never the tune itself: that belongs to the bells people ring.
    line = [("D4", 2), ("B3", 1), ("D4", 1), ("F#4", 2), ("D4", 1), ("E4", 1), ("F#4", 2), ("G4", 1), ("F#4", 1), ("G4", 1), ("B4", 1), ("A4", 1), ("F#4", 1)]
    under = [("A3", 2), ("G3", 1), ("A3", 1), ("B3", 2), ("B3", 1), ("C#4", 1), ("D4", 2), ("D4", 1), ("D4", 1), ("E4", 1), ("G4", 1), ("E4", 1), ("D4", 1)]
    for start in (0, 16):
        for voice, where, gain in ((line, .25, .17), (under, -.25, .14)):
            bar = start
            for note, bars in voice:
                breath.add(reed(note, round(bars * 6 * breath.eighth * .97, 3), .75, 1, .22, .4), bar * 6, gain, where, .01)
                bar += bars
    return {n: x.finish(2.0, .36) for n, x in zip(names, (heart, low_, high_, breath))}


def ending():
    p = Piece("end", 40, 186)
    p.chords(0, UNDER, SPARSE, .28, -.3, .6)
    p.bass(0, UNDER, [(0, 1)], .28)
    for i, phrase in enumerate(TUNE):
        p.tune(i * 4, phrase, .40, "harp", .2, 0, .4)
        if i >= 2:
            p.tune(i * 4, phrase, .18, "reed", .3, 0, .6)
    p.chords(16, ["G", "D", "Em", "A"], ROLL, .27, -.3, .55)
    p.bass(16, ["G", "D", "Em", "A"], [(0, 1)], .3)
    p.chords(20, UNDER, ROLL, .27, -.35, .5)
    p.bass(20, UNDER, [(0, 1), (4, .5)], .34)
    p.hand(16, 22, [(0, "low", .8), (2, "tap", .35), (4, "tap", .45), (5, "tap", .2)], .24)
    for i, phrase in enumerate(TUNE):
        p.tune(20 + i * 4, phrase, .27, "reed", .22, 0, .5)
        p.tune(20 + i * 4, phrase, .32, "harp", -.1, -1, .4)
    p.tune(20, CALL, .13, "bells", .35)
    p.tune(32, HOME, .13, "bells", .35)
    for i, note in enumerate(("F#4", "E4", "D4", "D4", "F#4", "A4", "B4", "A4", "F#4", "A4", "G4", "G4", "F#4", "F#4", "E4", "F#4")):  # company, a third below
        p.add(reed(note, round(5.7 * p.eighth, 3), .8, 2, .12, .25), (20 + i) * 6, .13, -.3, .01)
    p.hold(20, 15.5, "D3", .08)
    p.chords(36, ["D", "G", "As", "D"], SPARSE, .28, -.25, .65, "harp", 3.4)
    p.bass(36, ["D", "G", "As", "D"], [(0, 1)], .26)
    return {"end": p.finish(1.9, .34)}


def signed():
    """A name in the book: the call once, on strings. Not a loop."""
    step = 60 / 210
    y = np.zeros((secs(24 * step + 3.0), 2))
    for at, long, note in CALL:
        for x, gain, where in ((pluck(note, 3.2, .4, 1, "harp"), .5, .2), (pluck(shift(note, -1), 3.2, .6, 2), .3, -.2)):
            i = secs(at * step)
            y[i:i + len(x)] += (pan(x, where) * gain)[: len(y) - i]
    return ends(wet(y, room(1.8), .3)[: len(y)], .001, 1.2)


PIECES = {"title": title, "harbour": harbour, "fly": fly, "fight": fight, "cloud": cloud, "fall": fall, "crossing": crossing, "end": ending}


def make(only=""):
    for name, build in PIECES.items():
        if only and only not in name:
            continue
        parts = build()
        whole = sum(parts.values())
        target = MASTER - 8 if name == "cloud" else MASTER
        gain = target - loudness(whole)
        gain -= max(0, peak(whole * db(gain)) + 1.5)
        for part, x in parts.items():
            write(f"music_{part}.ogg", x * db(gain), 4)
        print(f"{name:10} {len(whole) / SR:6.2f} s  {loudness(whole) + gain:6.1f} LUFS  peak {peak(whole) + gain:5.1f} dB  " +
              " ".join(f"{k}:{loudness(x) + gain:.1f}" for k, x in parts.items()), flush=True)
    if only in "signed":
        write("name_signed.ogg", level(signed(), MASTER), 5)
    theme = {
        "about": "Written by sound/make from notes.py. Do not edit. The six bells of Ilka's mother, in the order that plays the tune.",
        "bells": [{"order": i + 1, "note": n, "hz": round(hz(n), 2), "file": f"theme_bell_{i + 1}.ogg", "starts_at_eighth": notes.THEME_TIME[i][0]} for i, n in enumerate(notes.THEME)],
        "seconds_for_an_eighth": 0.32,
        "pilots": {k: v[0] for k, v in notes.PILOTS.items()},
        "harbours": notes.HARBOURS,
    }
    part = HERE.parent / "theme.json.part"
    part.write_text(json.dumps(theme, indent=1) + "\n")
    os.replace(part, HERE.parent / "theme.json")
