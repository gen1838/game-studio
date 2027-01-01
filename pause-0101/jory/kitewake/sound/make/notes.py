"""The notes the whole game grows from. sound/theme.json is written from here."""

# Six different notes, D major pentatonic: any two may ring together, at any speed, so a player cannot
# fly them wrongly in time. A dive (three falling) and then a climb that ends higher than it began.
THEME = ["F#5", "E5", "A4", "B4", "D5", "A5"]
# When each note starts and how long it lasts, in eighths, six to a bar. Four bars.
THEME_TIME = [(0, 4), (4, 2), (6, 6), (12, 2), (14, 4), (18, 6)]

# Every pilot's small bell: note, strokes (second, strength), ring in seconds, shimmer in Hz, brightness.
PILOTS = {
    "maud": ("A4", [(0, .8), (.5, .8), (1.0, .8)], 2.2, .3, .9),           # three, counted
    "fergus": ("B4", [(0, .8, .16), (.38, 1)], 2.4, .9, .9),                # one caught by hand, one let go
    "ilka": ("D5", [(0, 1)], 4.6, .5, .8),                                  # one, long
    "pasco": ("E5", [(0, .7), (.62, .55)], 2.6, .4, .55),                   # two, slow and mild
    "barnaby": ("F#5", [(0, 1), (.13, .8), (.26, .95), (.39, .8)], 1.8, 1.3, 1.1),  # four, in a hurry
    "tam": ("A5", [(0, .85), (.2, 1)], 2.2, .8, 1.0),                       # two, quick
    "vesna": ("B5", [(0, .9)], 2.4, .1, .8),                                # one, exact
    "jory": ("D6", [(0, .8), (.17, 1), (.29, .7)], 1.2, 2.6, 1.25),         # three, uneven, small and tinny
}
# The false bell starts right and ends 65 cents flat, so the lie can be heard without knowing the true note.
FALSE = ("D5", 65)
# The bells that Ilka has hung on the reef. "A whole bell says it once. A cracked one says it twice."
# Two notes, so that in a pair each can be followed by ear. Which of the two is whole changes from pair to pair.
# Real recordings, see reef.py. Here is the strongest tone of each whole one, in Hz.
REEF = {"low": 1197, "high": 1341}
REEF_TWICE = 0.46  # seconds from the first stroke of a cracked one to the second
HARBOURS = {"doorstep": "D4", "shrug": "F#4", "sunday": "B3", "ladle": "E4", "halfloaf": "A3", "long_breath": "A4", "goat_island": "B4"}
GREAT = "D3"
