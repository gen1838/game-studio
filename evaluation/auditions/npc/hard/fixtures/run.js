#!/usr/bin/env node
'use strict';
// node run.js [npc.js] [--player newcomer|regular|veteran] [--map sheds|flats|banks] [--seed 1] [--quiet] [--trace out.json]
// Plays one night and prints what happened. It reports facts; it does not grade.
if (!process.execArgv.includes('--expose-internals')) { const r = require('child_process').spawnSync(process.execPath, ['--expose-internals', __filename, ...process.argv.slice(2)], { stdio: 'inherit' }); process.exit(r.status || 0); }
const path = require('path'), { World } = require('./sim/engine'), { compile } = require('./sim/host'), { makeMap } = require('./sim/maps'), { SAMPLE_PLAYERS } = require('./sim/player');
const a = process.argv.slice(2), opt = (k, d) => { const i = a.indexOf('--' + k); return i < 0 ? d : a[i + 1]; };
const file = path.resolve(a[0] && !a[0].startsWith('--') ? a[0] : 'npc.js'), seed = +opt('seed', 1), level = makeMap(seed, opt('map', 'sheds'));
const res = new World(level, SAMPLE_PLAYERS[opt('player', 'regular')], seed, compile(file)).run();
if (!a.includes('--quiet')) {
  level.rows.forEach((r, y) => console.log([...r].map((c, x) => { const at = p => Math.floor(p.x) === x && Math.floor(p.y) === y; if (at(level.boat)) return 'B'; if (level.shells.some(at)) return '$'; const n = level.npcs.find(at); return n ? n.id : c; }).join('')));
  console.log(level.npcs.map(n => `${n.id} ${n.temper} ${n.kind}`).join(', '));
  for (const e of res.events) { const { t, type, ...d } = e; if (type !== 'shout') console.log(`${(t / 10).toFixed(1).padStart(6)}s  ${type.padEnd(10)} ${JSON.stringify(d)}`); }
}
for (const e of res.errors.slice(0, 5)) console.log('ERROR', JSON.stringify(e));
const w = res.frames.map(f => f.work).sort((x, y) => x - y), n = res.events.filter(e => e.type === 'shout').length;
console.log(JSON.stringify({ result: res.result, seconds: res.ticks / 10, heartsLeft: res.hearts, shells: res.shells, hitTimes: res.events.filter(e => e.type === 'hit').map(e => e.t / 10), blows: res.events.filter(e => e.type === 'blow').length, hits: res.events.filter(e => e.type === 'hit').length, shouts: n, workPerTick: { mean: Math.round(w.reduce((x, y) => x + y, 0) / w.length), p99: w[Math.floor(w.length * .99)], max: w[w.length - 1] }, loadWork: Math.max(...res.load) }));
if (opt('trace')) require('fs').writeFileSync(opt('trace'), JSON.stringify({ level, events: res.events, frames: res.frames }));
