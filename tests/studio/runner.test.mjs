// Runs the ticket runner in a throwaway copy, with a fake game build so it stays fast.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { cpSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';

function copy(t) {
  const dir = mkdtempSync(join(tmpdir(), 'studio-test-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  for (const p of ['studio', 'game', 'tickets', 'package.json', 'tests/developer', '.gitignore']) cpSync(p, join(dir, p), { recursive: true });
  rmSync(join(dir, 'studio/state'), { recursive: true, force: true });
  const git = (...a) => execFileSync('git', ['-c', 'user.name=t', '-c', 'user.email=t@example.com', '-c', 'commit.gpgsign=false', ...a], { cwd: dir });
  git('init', '-q'); git('add', '-A'); git('commit', '-qm', 'base');
  const studio = (...a) => { const r = spawnSync(process.execPath, ['studio/studio.mjs', ...a], { cwd: dir, encoding: 'utf8' }); return { ok: r.status === 0, text: r.stdout + r.stderr }; };
  const edit = (p, f) => writeFileSync(join(dir, p), f(readFileSync(join(dir, p), 'utf8')));
  const ticket = (id, change) => edit(`tickets/${id}.json`, (s) => { const o = JSON.parse(s); change(o); return JSON.stringify(o); });
  return { dir, studio, edit, ticket };
}
function report(s, dir, change = () => {}) {
  const id = JSON.parse(readFileSync(join(dir, 'studio/state/state.json'))).tickets.DASH_01.builds.at(-1);
  mkdirSync(join(dir, `evidence/${id}`), { recursive: true }); mkdirSync(join(dir, 'tests/qa/reports'), { recursive: true });
  writeFileSync(join(dir, `evidence/${id}/a.png`), 'x');
  const ticket = JSON.parse(readFileSync(join(dir, 'tickets/DASH_01.json'))), ids = ticket.acceptance.map((a) => a.id);
  const suite = { checks: ids.map((i) => ({ id: i, status: 'PASS' })) };
  const r = { task_id: 'DASH_01', revision: ticket.revision, role: 'qa', build_id: id, checks: ids.map((i) => ({ id: i, status: 'PASS', observed: 'seen', evidence: [`evidence/${id}/a.png`] })) };
  change(r, suite);
  writeFileSync(join(dir, `evidence/${id}/acceptance.json`), JSON.stringify(suite));
  writeFileSync(join(dir, 'tests/qa/reports/r.json'), JSON.stringify(r));
  return s('verdict', 'DASH_01', 'tests/qa/reports/r.json');
}

test('two tickets that need the same file cannot both start', (t) => {
  const { studio, ticket } = copy(t);
  ticket('DASH_UI_01', (o) => { o.owner = 'architect'; o.edit_scope = ['game/src/player/dash.js']; });
  assert.ok(studio('start', 'DASH_01').ok);
  const second = studio('start', 'DASH_UI_01');
  assert.ok(!second.ok && second.text.includes('both need'), second.text);
});
test('bad tickets are refused', (t) => {
  const { studio, ticket } = copy(t);
  ticket('DASH_01', (o) => { o.reviewer = 'gameplay'; o.dependencies = ['NOPE']; o.edit_scope.push('tests/acceptance/'); });
  const r = studio('validate', 'DASH_01');
  for (const w of ['review their own work', 'NOPE is not finished', 'may not write', 'protected']) assert.ok(r.text.includes(w), r.text);
});
test('a build stops when someone changed a file outside scope', (t) => {
  const { studio, edit } = copy(t);
  studio('start', 'DASH_01');
  edit('game/src/ui/hud.js', (s) => s + '\n');
  const r = studio('build', 'DASH_01');
  assert.ok(!r.ok && r.text.includes('game/src/ui/hud.js'), r.text);
});
test('verdicts need every check, real evidence and the protected suite', (t) => {
  const { dir, studio } = copy(t);
  studio('start', 'DASH_01'); assert.ok(studio('build', 'DASH_01').ok);
  assert.match(report(studio, dir, (r) => r.checks.shift()).text, /A1 is missing/);
  assert.match(report(studio, dir, (r) => { r.checks[0].evidence = ['evidence/none.png']; }).text, /needs an observation and evidence/);
  assert.match(report(studio, dir, (r) => { r.build_id = 'test-000000000000'; }).text, /latest build/);
  assert.match(report(studio, dir, (r) => { r.role = 'gameplay'; }).text, /must come from qa/);
  assert.match(report(studio, dir, (r) => { r.checks[0].status = 'NOT_RUN'; }).text, /^NOT_RUN/);
  assert.match(report(studio, dir, (r, s) => { s.checks[0].status = 'FAIL'; }).text, /^FAIL .*A1/);
  assert.match(report(studio, dir).text, /^PASS/);
  assert.ok(studio('approve', 'DASH_01').ok);
});
test('the third failure goes back to the lead and frees the files', (t) => {
  const { dir, studio } = copy(t);
  studio('start', 'DASH_01'); studio('build', 'DASH_01');
  const fail = () => report(studio, dir, (r) => { r.checks[0].status = 'FAIL'; }).text;
  assert.match(fail(), /round 1 of 2/); assert.match(fail(), /round 2 of 2/); assert.match(fail(), /goes back to the studio lead/);
  // The owner records a lesson, or the lead waives it, before new work.
  assert.match(studio('start', 'DASH_01').text, /owes a lesson/);
  assert.ok(studio('waive', 'gameplay', 'covered by an existing lesson').ok);
  assert.ok(studio('start', 'DASH_01').ok);
});
test('running out of time stops the build', (t) => {
  const { studio, edit } = copy(t);
  studio('start', 'DASH_01');
  edit('studio/state/state.json', (s) => s.replace(/"started_at": ".*?"/, '"started_at": "2020-01-01T00:00:00Z"'));
  assert.match(studio('build', 'DASH_01').text, /minutes used of 60/);
});
