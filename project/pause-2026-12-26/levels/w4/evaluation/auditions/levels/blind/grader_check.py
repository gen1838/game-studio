"""Usage: python3 grader_check.py level-next.json
Explores every state a player can reach. Prints what the rubric needs."""
import json, sys
from collections import deque
FULL = 12
L = json.load(open(sys.argv[1])); R = L['rooms']; E = L['links']
def enter(room, oil, lev):
    return FULL if R[room].get('well') else oil
def moves(s):
    room, oil, bell, lev, save = s
    out = []
    if R[room].get('item') == 'bell' and not bell: out.append(('take bell', (room, oil, True, lev, save)))
    if R[room].get('lever') and R[room]['lever'] not in lev: out.append(('pull ' + R[room]['lever'], (room, oil, bell, lev | {R[room]['lever']}, save)))
    for e in E:
        for a, b in ((e['from'], e['to']), (e['to'], e['from'])):
            if room != a or (e.get('one_way') and a != e['from']): continue
            if e.get('needs_lever') and e['needs_lever'] not in lev: continue
            if e.get('needs_item') and not bell: continue
            c = e['oil'] * (2 if bell else 1)
            if c > oil: continue
            o = enter(b, oil - c, lev)
            sv = (b, o, bell, lev) if R[b].get('bench') else save
            out.append((b, (b, o, bell, lev, sv)))
    if save: out.append(('RETURN', (save[0], save[1], save[2], save[3], save)))
    return out
s0 = (L['start'], FULL, False, frozenset(), (L['start'], FULL, False, frozenset()))
seen = {s0: None}; q = deque([s0]); rev = {}
while q:
    s = q.popleft()
    if s[0] == L['exit']: continue
    for n, t in moves(s):
        rev.setdefault(t, []).append(s)
        if t not in seen: seen[t] = (s, n); q.append(t)
good = {s for s in seen if s[0] == L['exit']}; q = deque(good)
while q:
    for p in rev.get(q.popleft(), []):
        if p not in good: good.add(p); q.append(p)
def path(s):
    p = []
    while seen[s]: s, n = seen[s]; p.append(n)
    return ' > '.join(reversed(p))
stuck = [s for s in seen if s not in good]
print('states', len(seen), '| exit reachable:', any(s[0] == L['exit'] for s in seen), '| stuck states:', len(stuck))
if stuck: print('  shortest way to get stuck:', min((path(s) for s in stuck), key=lambda p: p.count('>')), )
# bell on first sight
def cost(a, b):
    c = [e['oil'] for e in E if a in (e['from'], e['to']) and b in (e['from'], e['to']) and not e.get('needs_lever') and (not e.get('one_way') or e['from'] == a)]
    return min(c) if c else None
oil, bell, log = FULL, False, []
for a, b in zip(['gatehouse', 'cloister', 'crypt', 'ossuary'], ['cloister', 'crypt', 'ossuary', 'cistern']):
    if R[a].get('item') == 'bell': bell = True
    c = cost(a, b)
    if c is None: log.append(f'{a}->{b} has no link'); break
    oil -= c * (2 if bell else 1); log.append(f'{b} {oil}')
    if oil < 0: break
    if b != 'cistern' and R[b].get('well'): oil = FULL
print('bell on first sight, oil on arrival:', ', '.join(log), '| target 1 to 3 at the cistern')
print('wells:', [r for r in R if R[r].get('well')], '| benches:', [r for r in R if R[r].get('bench')])
print('threats in a bench room:', [r for r in R if R[r].get('bench') and R[r]['threats']])
met = set()
for r in ['gatehouse', 'cloister', 'crypt', 'ossuary', 'cistern', 'gallery', 'nave', 'tower']:
    new = set(R[r]['threats']) - met
    if new and len(R[r]['threats']) > 1: print('first met in company:', sorted(new), 'in', r)
    met |= new
print('gallery threats:', R['gallery']['threats'], '| rooms', len(R), '| links', len(E))
