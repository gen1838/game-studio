"""Ninety seconds for the owner to listen to, mixed from the finished files at the levels of the game (mix.json)."""
from pathlib import Path

import notes
from check import FILES, MIX, read
from synth import *

OUT = HERE.parents[2] / "project" / "audio"
LONG = 90
MUSIC = {f: m["db"] for m in MIX["music"].values() if isinstance(m, dict) for f in m["files"]}
CUE = {f: c["db"] for n, c in MIX["cues"].items() if n not in ("whistle_other", "rock", "hit_far", "fire_other") for f in c["files"]}
AIR = {f"wind_{k}.ogg": MIX["air"][k]["db"] for k in ("calm", "level", "fast")} | {"flutter.ogg": MIX["air"]["flutter"]["db"], "harbour_air.ogg": MIX["air"]["harbour"]["db"]}


class Mix:
    def __init__(self):
        n = secs(LONG)
        self.tracks = {k: np.zeros((n, 2)) for k in ("music", "air", "kites", "bells", "warning", "voices")}
        self.ducks = {k: np.zeros(n) for k in self.tracks}
        self.list = []

    def say(self, at, what):
        self.list.append((at, what))

    def put(self, track, name, at, start=0.0, length=None, db_=0.0, fade=(0.0, 0.0), envelope=None, where=0.0):
        x = read(FILES / name)
        if length and secs(start + length) > len(x):
            x = np.concatenate([x] * int(np.ceil((start + length) * SR / len(x) + 1)))
        x = x[secs(start): secs(start + length) if length else None].copy()
        x *= db(db_ + MUSIC.get(name, CUE.get(name, AIR.get(name, 0.0))))
        if envelope:
            x *= curve(len(x), envelope)[:, None]
        if fade[0]:
            x[:secs(fade[0])] *= np.sin(ramp(secs(fade[0]), 0, 1) * np.pi / 2)[:, None]
        if fade[1]:
            x[-secs(fade[1]):] *= np.sin(ramp(secs(fade[1]), 1, 0) * np.pi / 2)[:, None]
        if where:
            x = pan(x.mean(1), where) * 1.4
        i = secs(at)
        x = x[: len(self.tracks[track]) - i]
        self.tracks[track][i:i + len(x)] += x

    def duck(self, why, at):
        for track, bus in (("music", "Music"), ("air", "Air"), ("kites", "Kites"), ("bells", "Bells"), ("voices", "Voices")):
            to = MIX["ducks"][why].get(bus, 0)
            hold = MIX["ducks"][why]["hold"]
            e = np.interp(tt(secs(LONG)), [at, at + 0.04, at + hold, at + hold + 0.6], [0, to, to, 0], 0, 0)
            self.ducks[track] = np.minimum(self.ducks[track], e)

    def whistle(self, side, at):
        self.put("warning", f"whistle_{side}.wav", at)
        self.duck("warning", at)

    def finish(self):
        volume = {"music": .8, "air": .8, "kites": .8, "bells": 1, "warning": 1, "voices": .8}
        y = sum(x * (db(self.ducks[k]) * volume[k])[:, None] for k, x in self.tracks.items())
        return y


def main():
    m = Mix()
    m.say(0, "Title: the tune on strings")
    m.put("music", "music_title.ogg", 0, 9.7, 11.0, 2, (0.05, 1.6))
    m.say(10, "Flying: slow, level, fast. The wind changes, the music stays")
    m.put("air", "wind_calm.ogg", 9.5, 0, 6, 0, (0.8, 0), [(0, 1), (3, 1), (5, 0)])
    m.put("air", "wind_level.ogg", 11.5, 0, 18, 0, (0, 1), [(0, 0), (2, 1), (4, 1), (6.5, 0.3), (9, 0.9), (18, 0.9)])
    m.put("air", "wind_fast.ogg", 15, 0, 8, 0, (0, 0), [(0, 0), (3, 1), (5, 1), (8, 0)])
    m.put("music", "music_fly.ogg", 10, 31.3, 16.5, 0, (1.2, 1.5))
    m.say(20, "The warning whistle: from the left, from the right, from behind")
    for at, side in ((20, "left"), (22, "right"), (24, "behind")):
        m.whistle(side, at)
    m.say(26, "A fight: one layer of music, then two, then all three")
    for i, at in enumerate((26, 29, 32)):
        m.put("music", f"music_fight_{i + 1}.ogg", at, at - 26 + 7.62, 38.5 - at, 0, (0.4, 2.0))
    m.put("air", "wind_fast.ogg", 27, 3, 11.5, -2, (1, 1.5))
    for i in range(6):
        m.put("kites", f"fire_{i % 3 + 1}.wav", 28 + 0.2 * i)
    for i in range(3):
        m.put("kites", f"hit_them_{i + 1}.wav", 28.7 + 0.2 * i)
    m.whistle("right", 31.0)
    m.put("kites", "slip.wav", 32.0)
    for i in range(4):
        m.put("kites", f"bolt_pass_{i % 3 + 1}.wav", 32.3 + 0.25 * i, where=(-.5, .4, -.3, .6)[i])
    m.put("kites", "spring_burst.wav", 33.4)
    m.put("kites", "opened.wav", 33.9)
    m.whistle("left", 35.0)
    m.put("kites", "hit_you_1.wav", 36.3)
    m.put("kites", "hit_you_2.wav", 36.55)
    m.put("kites", "tear.wav", 36.6)
    m.say(39, "Inside cloud: almost nothing. Ilka's bell 50 metres away, then 400")
    m.put("kites", "cloud_in.wav", 38.6)
    m.put("music", "music_cloud.ogg", 38, 2, 11, 0, (1.5, 1.5))
    m.put("bells", "pilot_ilka.ogg", 40.2, db_=MIX["bells"]["db"] - 3.8, where=0.5)
    m.duck("bell", 40.2)
    m.put("bells", "pilot_ilka.ogg", 44.4, db_=MIX["bells"]["db"] - 14.6, where=-0.4)
    m.duck("bell", 44.4)
    m.say(48.5, "Eight small bells: Maud, Fergus, Ilka, Pasco, Barnaby, Tam, Vesna, Jory")
    at = 48.5
    for who, gap in zip(notes.PILOTS, (1.6, 1.2, 1.2, 1.4, 1.1, 1.1, 1.1, 1.2)):
        m.put("bells", f"pilot_{who}.ogg", at, length=min(gap + 0.8, 2.4), db_=-2, fade=(0, 0.7))
        at += gap
    m.say(58.7, "Fergus's false bell: the second stroke is flat")
    m.put("bells", "bell_false.ogg", 58.7, db_=0)
    m.say(61.5, "Maud's great bell")
    m.put("bells", "bell_great.ogg", 61.5, length=6.0, db_=1, fade=(0, 2.0))
    m.say(66, "The six bells of Ilka's mother, brushed in the right order")
    for i, (start, _) in enumerate(notes.THEME_TIME):
        m.put("bells", f"theme_bell_{i + 1}.ogg", 66 + start * 0.21, length=3.4, db_=-1, fade=(0, 1.0))
    m.say(72, "Harbour: Doorstep's bell, then Ilka, Vesna, Pasco, Tam, Barnaby, Maud, Fergus, Jory")
    m.put("music", "music_harbour.ogg", 71.5, 27.6, 9.5, 0, (1.0, 1.2))
    m.put("air", "harbour_air.ogg", 71.5, 2, 9.5, 0, (1.0, 1.2))
    m.put("bells", "harbour_doorstep.ogg", 71.9, length=2.4, db_=-6, fade=(0, 1.2))
    for i, who in enumerate(("ilka", "vesna", "pasco", "tam", "barnaby", "maud", "fergus", "jory")):
        m.put("voices", f"speaker_{who}.wav", 73.2 + 0.93 * i, db_=MIX["cues"]["speaker"]["db"])
    m.say(80.7, "After Jory's fall: the tune dives and does not climb")
    m.put("music", "music_fall.ogg", 80.7, 0, 4.4, 1, (0.02, 0.8))
    m.say(84.5, "The end: everyone together")
    m.put("music", "music_end.ogg", 84.5, 20 * 6 * easy(int(round(60 / 186 * SR / 2)) * 2, 2) / SR, 5.5, 0, (0.3, 1.3))
    y = m.finish()
    y = y * db(min(3.0, -1.2 - peak(y)))
    y = ends(y, 0.005, 0.5)
    write("kitewake-sampler.mp3", y, 2, OUT)
    print(f"{len(y) / SR:.0f} s, {loudness(y):.1f} LUFS, peak {peak(y):.1f} dB")
    for at, what in m.list:
        print(f"{int(at // 60)}:{at % 60:04.1f}  {what}")
    return y


def steam():
    """The machines alone, louder than in the game, where they stay in the background."""
    y = np.zeros((secs(66), 2))
    at = 0.0
    for name, start, length, what in (
            ("steam_3.wav", 0, 1.3, "House steam: three small puffs"), ("steam_valve.wav", 0, 2.9, "Safety valve"), ("gears.ogg", 3, 6, "Harbour gear and winch"),
            ("machine_doorstep.ogg", 0.5, 5, "Doorstep: the honey hoist coughs"), ("machine_shrug.ogg", 0, 6, "Shrug: belt and clay"), ("machine_sunday.ogg", 0, 5, "Sunday: the clock"),
            ("machine_halfloaf.ogg", 1, 4, "Halfloaf: the Tally"), ("machine_long_breath.ogg", 0.5, 4, "Long Breath: warm pipes"), ("machine_goat_island.ogg", 0, 7, "Mind the Goat: the wheel"),
            ("machine_ladle.ogg", 0, 6.4, "Ladle: the bellows"), ("machine_stops.ogg", 0, 9.5, "Flight 22: the bellows stop")):
        x = ends(read(FILES / name)[secs(start):secs(start + length)], 0.02, 0.05 if length < 3 else 0.5)
        i = secs(at)
        y[i:i + len(x)] += x
        print(f"{int(at // 60)}:{at % 60:04.1f}  {what}")
        at += length + 0.6
    write("kitewake-steam.mp3", y, 2, OUT)
    print(f"{loudness(y):.1f} LUFS, peak {peak(y):.1f} dB")


def climb():
    """Speed with closed eyes, at the levels of the game: first without music, then with it."""
    air = MIX["air"]
    path = ((0, 34), (3, 34), (8, 58), (11, 50), (17, 20), (27, 20), (31, 15), (33, 15), (37, 30), (57, 30), (60, 34), (63, 20), (73, 20), (76, 34))
    lift = ((0, 0), (39, 0), (41, 8), (46, 8), (48, 0), (50, -6), (55, -6), (57, 0), (76, 0))
    n = secs(76)
    line = lambda points, at: np.interp(at, *zip(*points))
    v, up = (line(points, tt(n)) for points in (path, lift))
    loop = lambda f: np.resize(read(FILES / f), (n, 2)) * .8
    y = sum(loop(f"wind_{k}.ogg") * (db(air[k]["db"]) * np.sin(line(air[k]["speeds"], v) * np.pi / 2))[:, None] for k in ("calm", "level", "fast"))
    y += sum(loop(f"{k}.ogg") * (db(air[k]["db"]) * line(air[k]["speeds"], v))[:, None] for k in ("luff", "flutter"))
    y += loop("air_warm.ogg") * (db(air["warm"]["db"]) * line(air["warm"]["lifts"], up))[:, None]
    y += loop("air_sinking.ogg") * (db(air["sinking"]["db"]) * line(air["sinking"]["lifts"], -up))[:, None]
    y += loop("music_fly.ogg") * (db(MIX["music"]["fly"]["db"]) * curve(n, [(0, 0), (58, 0), (60, 1), (76, 1)]))[:, None]
    write("kitewake-climb.mp3", ends(y * db(6), 0.2, 1.0), 2, OUT)
    print(f"{loudness(y):.1f} LUFS in the game; the file is 6 dB louder, peak {peak(y) + 6:.1f} dB")
    for at, what in ((0, "Level flight, 34 m/s"), (3, "Dive to 58"), (11, "Climb: the wind thins out"), (17, "The slow climb, 20 m/s: a light flutter"), (27, "Slower, to 15: clear flutter"),
                     (33, "Speed comes back, 30"), (39, "Warm air, it carries you"), (48, "Sinking air, it lets you down"), (58, "With music: 34, then the slow climb at 20")):
        print(f"{at // 60}:{at % 60:02}  {what}")


if __name__ == "__main__":
    main()
