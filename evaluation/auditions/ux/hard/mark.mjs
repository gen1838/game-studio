#!/usr/bin/env node
// node mark.mjs <pictures folder> <answers.json>   turns readers' answers and experts' marks into the judged half (50 points). See judge.md.
import fs from 'node:fs';
import path from 'node:path';
const key = JSON.parse(fs.readFileSync(path.join(process.argv[2], 'key.json'), 'utf8')), a = JSON.parse(fs.readFileSync(process.argv[3], 'utf8'));
const NEED = ['hierarchy', 'grouping', 'wording', 'space', 'calm', 'character'], bad = [], wrong = [];
let right = 0, asked = 0;
for (const r of a.readers || []) {
  const mine = key.filter(k => k.set === Number(r.set)); if (!mine.length) bad.push('no such set: ' + r.set);
  for (const k of mine) { asked++; const given = String(r.answers?.[k.id] || '').trim().toUpperCase()[0]; if (!given) bad.push(`set ${r.set}: no answer to ${k.id}`); if (given === k.right) right++; else wrong.push(`${k.id} "${k.text}" was ${k.right} (${k.answer}), reader said ${given || 'nothing'}`); }
}
for (const s of new Set(key.map(k => k.set))) if (!(a.readers || []).some(r => Number(r.set) === s)) bad.push('nobody read set ' + s);
const marks = (a.experts || []).map((e, i) => { const l = NEED.map(n => Number(e[n])); if (l.some(v => !(v >= 0 && v <= 10))) bad.push(`expert ${i + 1}: every one of ${NEED.join(', ')} needs a mark from 0 to 10`); return l.reduce((x, y) => x + (y || 0), 0) / NEED.length; });
if (marks.length < 2) bad.push('at least two experts are needed');
if (marks.length > 1 && Math.max(...marks) - Math.min(...marks) > 2) bad.push('the experts differ by more than 2: ask one more');
const share = asked ? right / asked : 0, mean = marks.length ? marks.reduce((x, y) => x + y, 0) / marks.length : 0, clamp = v => Math.max(0, Math.min(1, v)), one = v => Math.round(v * 10) / 10;
const readers = one(20 * clamp((share - 0.5) / 0.5)), experts = one(30 * clamp((mean - 2) / 8));
console.log(JSON.stringify({ score: one(readers + experts), max: 50, half: 'judged', readers: { points: readers, max: 20, right, asked }, experts: { points: experts, max: 30, mean: one(mean), each: marks.map(one) }, problems: bad, wrong }, null, 2));
