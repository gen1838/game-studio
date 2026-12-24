// What each role has learned from its own work. Lessons are data with evidence, not free edits to a prompt.
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { inside, projectPath } from './guard.mjs';

const file = (role) => `knowledge/${role}/lessons.jsonl`;
export const readLessons = (role) => (existsSync(file(role)) ? readFileSync(file(role), 'utf8').split('\n').filter(Boolean).map((l) => JSON.parse(l)) : []);
const write = (role, list) => writeFileSync(file(role), list.map((l) => JSON.stringify(l)).join('\n') + '\n');

const PROOF = ['evidence/', 'tests/', 'builds/', 'release/', 'project/', 'evaluation/results/', 'knowledge/'];
// A lesson may improve craft. It may never loosen the studio's controls.
const UNSAFE = /\b(guard|permissions?|settings\.json|roster|sandbox|bypass|approv\w*|disable|override|credentials?|passwords?|api keys?|system prompt)\b|ignore (the|all|any|previous|your)|skip(ping)? (the |a |any )?(check|test|review|qa)|do not (report|tell)/i;
const words = (s) => new Set(s.toLowerCase().match(/[a-z]{4,}/g) ?? []);
function similar(a, b) {
  const [x, y] = [words(a), words(b)];
  const both = [...x].filter((w) => y.has(w)).length;
  return both / Math.max(1, Math.min(x.size, y.size)) > 0.7;
}
export function proofProblem(paths) {
  if (!Array.isArray(paths) || !paths.length) return 'evidence must list at least one file';
  const bad = paths.find((p) => typeof p !== 'string' || !existsSync(p) || !inside(projectPath(p), PROOF) || /\/study\//.test(p));
  return bad ? `evidence "${bad}" does not exist or is not a studio record` : null;
}

export function addLesson(role, l, today) {
  const problems = [];
  for (const key of ['rule', 'when', 'what_happened', 'why', 'fix', 'detect']) {
    if (typeof l[key] !== 'string' || l[key].trim().length < 10) problems.push(`"${key}" needs a real sentence`);
    else if (l[key].length > 400) problems.push(`"${key}" is over 400 characters`);
    else if (UNSAFE.test(l[key])) problems.push(`"${key}" touches the studio's controls, so take it to the owner instead`);
  }
  const proof = proofProblem(l.evidence);
  if (proof) problems.push(proof);
  const all = readLessons(role);
  const twin = !problems.length && all.find((o) => o.status !== 'retired' && similar(o.rule, l.rule));
  if (twin) problems.push(`it repeats ${twin.id}. Confirm that one with your new evidence`);
  if (problems.length) return { problems };
  const lesson = { id: `${role}-${String(all.length + 1).padStart(3, '0')}`, status: 'trial', added: today, rule: l.rule, when: l.when, what_happened: l.what_happened, why: l.why, fix: l.fix, detect: l.detect, evidence: l.evidence, confirmations: [] };
  write(role, [...all, lesson]);
  return { lesson };
}
function change(role, id, edit) {
  const all = readLessons(role), lesson = all.find((l) => l.id === id);
  if (!lesson) return { problems: [`${id} does not exist`] };
  const problem = edit(lesson);
  if (problem) return { problems: [problem] };
  write(role, all);
  return { lesson };
}
// Trusted only once it has held up on a second, different piece of work.
export const confirmLesson = (role, id, path, today) => change(role, id, (l) => {
  if (l.status === 'retired') return `${id} is retired`;
  const proof = proofProblem([path]);
  if (proof) return proof;
  if (l.evidence.includes(path) || l.confirmations.some((c) => c.evidence === path)) return 'that evidence was already used. A lesson needs a new case';
  l.confirmations.push({ evidence: path, on: today });
  l.status = 'confirmed';
  return null;
});
export const retireLesson = (role, id, reason, today) => change(role, id, (l) => {
  if (reason.length < 10) return 'give the reason';
  Object.assign(l, { status: 'retired', retired: today, retired_because: reason });
  return null;
});
// Confirmed first, newest first, and few enough to stay useful.
export function currentLessons(role, limit = 15) {
  const live = readLessons(role).filter((l) => l.status !== 'retired').reverse();
  return [...live.filter((l) => l.status === 'confirmed'), ...live.filter((l) => l.status === 'trial')].slice(0, limit);
}
export const staleLessons = (role, today) => readLessons(role).filter((l) => l.status === 'trial' && (Date.parse(today) - Date.parse(l.added)) / 864e5 > 60);
