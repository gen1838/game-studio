// Runs the paperwork of an audition. The candidate and the grader are separate agents.
//   node evaluation/audition.mjs prepare <role> <set>             copies the task, never the rubric, to the candidate's folder
//   node evaluation/audition.mjs record <role> <set> <grade.json> files the work and adds the score to evaluation/results.jsonl
// Set "practice" was written by the author of the role's playbook, so it only shows that the notes are used.
// Any other set, such as "blind", was written by someone who had not seen the notes. Only those count.
import { appendFileSync, cpSync, existsSync, mkdirSync, readFileSync, readdirSync, renameSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

process.chdir(resolve(dirname(fileURLToPath(import.meta.url)), '..'));
const [action, role, set, file] = process.argv.slice(2);
const fail = (m) => { console.error('STOP  ' + m); process.exit(1); };
if (!/^[a-z]+$/.test(role ?? '') || !/^[a-z0-9]+$/.test(set ?? '')) fail('Give a role and a set, such as practice or blind.');
const exam = set === 'practice' ? `evaluation/auditions/${role}` : `evaluation/auditions/${role}/${set}`;
if (!existsSync(`${exam}/task.md`)) fail(`${exam}/task.md does not exist.`);
const desk = `knowledge/${role}/study/audition`;

if (action === 'prepare') {
  if (existsSync(desk)) fail(`${desk} already exists. Record or remove that attempt first.`);
  mkdirSync(desk, { recursive: true });
  cpSync(`${exam}/task.md`, `${desk}/task.md`);
  if (existsSync(`${exam}/fixtures`)) cpSync(`${exam}/fixtures`, `${desk}/fixtures`, { recursive: true });
  console.log(`OK    ${desk}/task.md`);
} else if (action === 'record') {
  // Grade: { "criteria": [{ "id", "critical", "pass", "why" }], "pass_mark": n }
  const g = JSON.parse(readFileSync(file, 'utf8'));
  if (!Array.isArray(g.criteria) || !g.criteria.length || !(g.pass_mark > 0)) fail('The grade needs criteria and a pass_mark.');
  for (const c of g.criteria) if (typeof c.pass !== 'boolean' || typeof c.critical !== 'boolean' || !c.why) fail(`${c.id} needs critical, pass and why.`);
  const passed = g.criteria.filter((c) => c.pass).length, missed = g.criteria.filter((c) => c.critical && !c.pass).map((c) => c.id);
  const pass = passed >= g.pass_mark && !missed.length;
  const at = new Date().toISOString().slice(0, 10);
  const attempt = (existsSync('evaluation/results') ? readdirSync('evaluation/results').filter((d) => d.startsWith(role + '-')).length : 0) + 1;
  const home = `evaluation/results/${role}-${attempt}`;
  mkdirSync('evaluation/results', { recursive: true });
  if (existsSync(desk)) renameSync(desk, home); else mkdirSync(home);
  writeFileSync(`${home}/grade.json`, JSON.stringify(g, null, 2) + '\n');
  appendFileSync('evaluation/results.jsonl', JSON.stringify({ role, set, attempt, at, passed, total: g.criteria.length, pass, critical_missed: missed }) + '\n');
  console.log(`${pass ? 'PASS ' : 'FAIL '} ${role} ${passed}/${g.criteria.length}${missed.length ? ', missed critical: ' + missed.join(', ') : ''}`);
} else fail('Use prepare or record.');
