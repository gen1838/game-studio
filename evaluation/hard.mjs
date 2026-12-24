// Sets up hard exam attempts so that only the notes differ. Rules: evaluation/HARD-EXAMS.md
//   node evaluation/hard.mjs freeze <dir>                       copies every role's notes to <dir>, once
//   node evaluation/hard.mjs desks <role> <dir> <frozen notes>   makes 3 desks with notes and 3 without, under random names
//   node evaluation/hard.mjs desk <role> <dir>                   makes one plain desk for calibration
// Put EXAMS=exams-3d in front to use evaluation/exams-3d/<role> (rules: evaluation/EXAMS-3D.md).
// The key to which desk is which is written to <dir>/<role>-key.json. Judges and graders never see it.
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { randomBytes, randomInt } from 'node:crypto';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const [action, a, b, c] = process.argv.slice(2);
const fail = (m) => { console.error('STOP  ' + m); process.exit(1); };

if (action === 'freeze') {
  if (!a || existsSync(a)) fail('Give a folder that does not exist yet.');
  for (const role of readdirSync(`${root}/knowledge`)) {
    const from = `${root}/knowledge/${role}`;
    if (!existsSync(`${from}/playbook.md`)) continue;
    mkdirSync(`${a}/${role}`, { recursive: true });
    // study/ is left out: it holds working papers, and could hold exam desks.
    for (const f of ['playbook.md', 'references.md', 'lessons.jsonl', 'topics']) if (existsSync(`${from}/${f}`)) cpSync(`${from}/${f}`, `${a}/${role}/${f}`, { recursive: true });
  }
  console.log(`OK    notes frozen in ${a}`);
} else if (action === 'desk' || action === 'desks') {
  const exam = process.env.EXAMS ? `${root}/evaluation/${process.env.EXAMS}/${a}` : `${root}/evaluation/auditions/${a}/hard`;
  if (!existsSync(`${exam}/task.md`)) fail(`${exam}/task.md does not exist.`);
  if (!b) fail('Give a folder.');
  const sides = action === 'desk' ? ['plain'] : ['plain', 'plain', 'plain', 'notes', 'notes', 'notes'];
  for (let i = sides.length - 1; i > 0; i--) { const j = randomInt(i + 1); [sides[i], sides[j]] = [sides[j], sides[i]]; }
  if (sides.includes('notes') && !['playbook.md', 'field-notes.md'].some((f) => existsSync(`${c}/${a}/${f}`))) fail('Give the folder with the frozen notes.');
  const key = {};
  for (const side of sides) {
    const id = randomBytes(3).toString('hex'), desk = `${b}/${id}`;
    mkdirSync(desk, { recursive: true });
    cpSync(`${exam}/task.md`, `${desk}/task.md`);
    // Some tasks speak of "fixtures/", others expect those files beside task.md.
    const flat = !readFileSync(`${exam}/task.md`, 'utf8').includes('fixtures/');
    if (existsSync(`${exam}/fixtures`)) cpSync(`${exam}/fixtures`, flat ? desk : `${desk}/fixtures`, { recursive: true });
    if (side === 'notes') cpSync(`${c}/${a}`, `${desk}/notes`, { recursive: true });
    key[id] = side;
  }
  writeFileSync(`${b}/${a}-${action === 'desk' ? 'calibration-' + Object.keys(key)[0] : 'key'}.json`, JSON.stringify(key, null, 2) + '\n');
  console.log(JSON.stringify(key));
} else fail('Use freeze, desk or desks.');
