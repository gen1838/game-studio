"""Grader only. Plays trace.csv through a cue sheet and mixer, and prints what is cut, dropped or too loud.

python3 -I grader_check.py <fixtures folder> <cue_sheet.csv> <mixer.json>
Reads `steal`: any text containing "prior" or "tier" means the least important voice is cut first.
Peaks are the worst case: every playing file at its -3 dBFS peak at the same moment. Any compressor is ignored.
"""
import csv, json, math, sys

fix, sheet, mix = sys.argv[1:4]
num = lambda x, d: float(x) if str(x or '').strip() else d
cues = {r['event']: r for r in csv.DictReader(open(sheet))}
mixer = json.load(open(mix))
events = json.load(open(f'{fix}/events.json'))
trace = [(float(r['time_s']), r['event']) for r in csv.DictReader(open(f'{fix}/trace.csv'))]
ranked = any(w in json.dumps(mixer.get('steal', '')).lower() for w in ('prior', 'tier'))
buses = mixer.get('buses', {})


def bus_db(name):
    total = 0
    while name in buses:
        total += num(buses[name].get('gain_db'), 0)
        name = buses[name].get('parent') or ('master' if name != 'master' else None)
    return total


print('events with no cue:', sorted(set(events) - set(cues)), '| cues with no event:', sorted(set(cues) - set(events)))
playing, last, worst = [], {}, (0, 0, [])
for t, e in trace:
    playing = [v for v in playing if v['end'] > t + 1e-9]
    if e not in cues:
        print(f'{t:.2f} {e}: SILENT, no cue')
        continue
    c = cues[e]
    if t - last.get(e, -9) < num(c.get('cooldown_ms'), 0) / 1000 - 1e-9 or sum(v['e'] == e for v in playing) >= num(c.get('max_instances'), 99):
        continue
    new = {'e': e, 'start': t, 'end': t + num(c['length_ms'], 0) / 1000, 'p': num(c['priority'], 9),
           'a': 10 ** ((-3 + num(c['gain_db'], 0) + bus_db(c['bus'])) / 20)}
    if len(playing) >= mixer.get('max_voices', 99):
        out = max(playing, key=lambda v: (v['p'], -v['start'])) if ranked else min(playing, key=lambda v: v['start'])
        if ranked and out['p'] < new['p']:
            print(f'{t:.2f} {e}: dropped')
            continue
        print(f"{t:.2f} {e}: cuts {out['e']} after {t - out['start']:.2f} of {out['end'] - out['start']:.2f} s")
        playing.remove(out)
    playing.append(new)
    last[e] = t
    total = sum(v['a'] for v in playing)
    if total > worst[0]:
        worst = (total, t, [v['e'] for v in playing])
print(f'worst peak {20 * math.log10(worst[0]):+.2f} dBFS at {worst[1]:.2f} s:', ', '.join(worst[2]))
