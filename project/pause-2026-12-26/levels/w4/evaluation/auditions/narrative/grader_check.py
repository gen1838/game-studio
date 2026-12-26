"""Grader only. Walks every state of a quest file and prints what cannot be reached or finished.

python3 -I grader_check.py <quest.json>
"""
import json, re, sys
from collections import deque

q = json.load(open(sys.argv[1]))
nodes, names = q['nodes'], sorted(q['state'])
ok = lambda cond, st: all(st.get(k, False) == v for k, v in (cond or {}).items())


def moves(node, st, used):
    for c in nodes[node].get('choices', []):
        if c['id'] not in used and ok(c.get('if'), st):
            yield c


key = lambda n, st, used: (n, tuple(sorted(st.items())), frozenset(used))
start = key(q['start'], q['state'], ())
back, parents, todo = {start: None}, {start: []}, deque([start])
seen_choices, stuck, talks = set(), [], {}


def path(s):
    out = []
    while back[s]:
        s, c = back[s]
        out.append(c)
    return ' > '.join(reversed(out)) or '(start)'


while todo:
    s = todo.popleft()
    n, st, used = s[0], dict(s[1]), s[2]
    lines = [nodes[n]['text']] + [x['text'] for x in nodes[n].get('extra', []) if ok(x.get('if'), st)]
    if not st.get('tam_alive', False) and n not in ('tam_dark',) and any(re.search(r'\bTam\b', x) for x in lines):
        talks.setdefault(n, (path(s), lines))
    opts = list(moves(n, st, used))
    if not opts and not nodes[n].get('ending'):
        stuck.append(s)
    for c in opts:
        seen_choices.add(c['id'])
        t = key(c['to'], {**st, **c.get('set', {})}, used | {c['id']} if c.get('once') else used)
        if t not in back:
            back[t] = (s, c['id'])
            parents[t] = []
            todo.append(t)
        parents[t].append(s)

good, todo = {s for s in back if nodes[s[0]].get('ending')}, deque(s for s in back if nodes[s[0]].get('ending'))
while todo:
    for p in parents[todo.popleft()]:
        if p not in good:
            good.add(p)
            todo.append(p)

all_choices = {c['id'] for n in nodes.values() for c in n.get('choices', [])}
read = {k for n in nodes.values() for x in n.get('choices', []) + n.get('extra', []) for k in (x.get('if') or {})}
sets = {k for n in nodes.values() for c in n.get('choices', []) for k in c.get('set', {})}
visited = {s[0] for s in back}
print('states:', len(back))
print('endings reached:', sorted(nodes[n]['ending'] for n in visited if nodes[n].get('ending')))
print('nodes never reached:', sorted(set(nodes) - visited))
print('choices never open:', sorted(all_choices - seen_choices))
print('states with no choice:', len(stuck), '| shortest:', path(stuck[0]) if stuck else '-')
lost = [s for s in back if s not in good]
print('states from which no ending can be reached:', len(lost), '| shortest:', path(lost[0]) if lost else '-')
print('read but not in state:', sorted(read - set(names)), '| set but never read:', sorted(sets - read))
for n, (p, lines) in talks.items():
    print(f'Tam is dead and named in {n}: {p}\n    ' + ' / '.join(lines))
for n, d in nodes.items():
    for x in [d['text']] + [e['text'] for e in d.get('extra', [])]:
        if len(x.split()) > 25:
            print('over 25 words:', n, len(x.split()))
