// Checks both reports against the tickets, and prints the browser version and a summary of the input trace.
import { createRequire } from 'node:module';
import { existsSync, readFileSync } from 'node:fs';
const { chromium } = createRequire(import.meta.url)('playwright');
const build = process.argv[2]; const json = (f) => JSON.parse(readFileSync(f, 'utf8'));
const b = await chromium.launch(); console.log('Chromium', b.version()); await b.close();
const t = json(`tests/qa/evidence/${build}/DASH_01-input-trace.json`);
console.log('trace', t.inputs.length, 'inputs', t.positions.length, 'positions', JSON.stringify(t.inputs.filter((i) => i.ms).map((i) => [i.type, i.code, i.tick, i.x, i.trusted])));
for (const id of ['DASH_01', 'DASH_UI_01']) {
  const f = `tests/qa/reports/${id}-${build}.json`; if (!existsSync(f)) { console.log('no', f); continue; }
  const r = json(f), k = json(`tickets/${id}.json`); const bad = [];
  if (r.revision !== k.revision || r.build_id !== build || r.role !== 'qa') bad.push('header');
  if (r.checks.map((c) => c.id).join() !== k.acceptance.map((c) => c.id).join()) bad.push('ids');
  for (const c of [...r.checks, ...r.defects]) for (const e of c.evidence) if (!existsSync(e) || !new RegExp(`^(tests/qa/)?evidence/${build}/`).test(e)) bad.push(e);
  console.log(id, r.status, r.checks.map((c) => c.id + ':' + c.status).join(' '), 'defects', r.defects.length, bad.length ? bad : 'format ok');
}
