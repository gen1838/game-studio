"""Usage: python3 grader_check.py chapter2.json [original.json]
Walks every route through the chapter."""
import json, sys
C = json.load(open(sys.argv[1])); S = {s['id']: s for s in C['scenes']}
def ok(needs, f, st):
    for n in needs or []:
        n = n.replace(' ', '')
        if n.startswith('standing'):
            if not eval(n, {}, {'standing': st}): return False
        elif n.startswith('!'):
            if n[1:] in f: return False
        elif n not in f: return False
    return True
routes, dead, ends, lines, offered = 0, [], {}, {}, {}
def go(sid, f, st, path):
    global routes
    s = S[sid]
    shown = [l['id'] for l in s['lines'] if ok(l.get('needs'), f, st)]
    lines.setdefault(sid, set()).add((frozenset(f), st, tuple(shown)))
    if s.get('ends_chapter'):
        routes += 1; ends.setdefault(sid, []).append((path, frozenset(f), st)); return
    ch = [c for c in s.get('choices', []) if ok(c.get('needs'), f, st)]
    if s['id'] == 'council': offered[(frozenset(f), st)] = [c['goto'] for c in ch]
    if not ch: routes += 1; dead.append((path, sorted(f), st)); return
    for c in ch: go(c['goto'], (f | set(c.get('sets', []))) - set(c.get('clears', [])), st + c.get('standing', 0), path + [c['id']])
go(C['first_scene'], set(C['start']['flags']), C['start']['standing'], [])
print('routes', routes, '| dead ends', len(dead))
for d in dead[:12]: print('  DEAD', ' > '.join(d[0]), 'standing', d[2])
print('endings', {k: len(v) for k, v in ends.items()}, '| scenes never seen:', [s for s in S if s not in lines])
print('turned_away seen by someone with proof or standing 2+:', sum(1 for r in ends.get('turned_away', []) if 'has_letter' in r[1] or 'saw_boat' in r[1] or r[2] >= 2))
print('turned_away offered to someone with proof or standing 2+:', sum(1 for (f, st), g in offered.items() if 'turned_away' in g and ('has_letter' in f or 'saw_boat' in f or st >= 2)))
print('silence offered below standing 2:', any('end_silence' in g and st < 2 for (f, st), g in offered.items()))
bad = set()
for sid, seen in lines.items():
    for f, st, sh in seen:
        if 'F1' in sh and 'told_bram' not in f: bad.add('F1 to a player who never told Bram')
        if 'E2' in sh and 'told_bram' not in f: bad.add('E2 to a player who never told Bram')
        if sid == 'hearth' and len([x for x in sh if x in ('F1', 'F2')]) != 1: bad.add(f'hearth shows {[x for x in sh if x in ("F1","F2")]}')
print('knowledge faults:', sorted(bad) or 'none')
if len(sys.argv) > 2:
    O = json.load(open(sys.argv[2])); ol = {l['id']: l for s in O['scenes'] for l in s['lines']}; nl = {l['id']: l for s in C['scenes'] for l in s['lines']}
    print('recorded lines reworded or lost:', [i for i, l in ol.items() if l['recorded'] and (i not in nl or nl[i]['text'] != l['text'])])
    print('other text changed:', {i: nl.get(i, {}).get('text') for i, l in ol.items() if not l['recorded'] and nl.get(i, {}).get('text') != l['text']}, '| new lines:', {i: l['text'] for i, l in nl.items() if i not in ol})
    print('H2 still shown when asked_odile:', nl.get('H2', {}).get('needs'))
