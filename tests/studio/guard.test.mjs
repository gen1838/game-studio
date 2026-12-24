import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import test from 'node:test';
import { decide } from '../../studio/guard.mjs';

const roster = JSON.parse(readFileSync('studio/roster.json', 'utf8'));
const idle = { tickets: {} };
const busy = { tickets: { T1: { status: 'active', owner: 'gameplay', edit_scope: ['game/src/player/'] } } };
const write = (agent_type, path, state = busy) => decide({ agent_type, tool_name: 'Write', tool_input: { file_path: resolve(path) } }, roster, state)?.decision ?? 'pass';
const bash = (agent_type, command) => decide({ agent_type, tool_name: 'Bash', tool_input: { command } }, roster, busy)?.decision ?? 'pass';
const read = (agent_type, tool_name, tool_input) => decide({ agent_type, tool_name, tool_input }, roster, busy)?.decision ?? 'pass';

test('owners write only inside an active ticket', () => {
  assert.equal(write('gameplay', 'game/src/player/dash.js'), 'pass');
  assert.equal(write('gameplay', 'game/src/player/dash.js', idle), 'deny');
  assert.equal(write('gameplay', 'game/src/world/sim.js'), 'deny');
  assert.equal(write('gameplay', 'game/src/ui/hud.js'), 'deny');
});
test('QA cannot touch the product or the protected suite', () => {
  assert.equal(write('qa', 'tests/qa/try.mjs'), 'pass');
  for (const p of ['game/src/player/dash.js', 'tests/acceptance/run.mjs', 'tests/lib.mjs']) assert.equal(write('qa', p), 'deny');
});
test('no role can edit rules of the studio, evidence or builds', () => {
  for (const r of roster.roles) for (const p of ['studio/state/state.json', 'studio/guard.mjs', '.claude/settings.json', 'evidence/x/a.json', 'builds/x/index.html', 'evaluation/README.md']) assert.equal(write(r.id, p), 'deny', `${r.id} ${p}`);
});
test('paths cannot escape', () => {
  assert.equal(write('qa', 'tests/qa/../../game/index.html'), 'deny');
  assert.equal(write('qa', '/tmp/x'), 'deny');
  assert.equal(write('qa', 'tests/qa-notes.md'), 'deny');
  assert.equal(write('gameplay', 'GAME/SRC/UI/hud.js'), 'deny');
});
test('shell commands are limited to plain allowed ones', () => {
  assert.equal(bash('qa', 'node tests/qa/try.mjs test-abc'), 'pass');
  for (const c of ['node tests/qa/x.mjs; rm -rf game', 'node tests/qa/../../x.mjs', 'echo hi > game/index.html', 'git diff --output=game/index.html', 'node studio/studio.mjs approve DASH_01', 'node studio/studio.mjs verdict DASH_01 x', 'curl example.com', 'lsof', 'git push']) assert.equal(bash('qa', c), 'deny', c);
  for (const r of roster.roles) assert.equal(bash(r.id, 'node studio/studio.mjs approve DASH_01'), 'deny');
});
test('evaluation exercises stay hidden', () => {
  assert.equal(read('qa', 'Read', { file_path: resolve('evaluation/README.md') }), 'deny');
  assert.equal(read('qa', 'Glob', { pattern: 'evaluation/**' }), 'deny');
  assert.equal(read('qa', 'Read', { file_path: resolve('docs/qa-guide.md') }), 'pass');
});
test('the main session asks the owner instead of being refused', () => {
  assert.equal(write(undefined, 'project/plan.md'), 'pass');
  assert.equal(write(undefined, 'game/index.html'), 'ask');
  assert.equal(bash(undefined, 'node studio/studio.mjs approve DASH_01'), 'ask');
});
test('unknown agents may read but not write', () => {
  assert.equal(write('general-purpose', 'project/x.md'), 'deny');
  assert.equal(read('Explore', 'Read', { file_path: resolve('README.md') }), 'pass');
});

test('history and wide diffs cannot reveal the hidden exercises', () => {
  const run = (command) => decide({ agent_type: 'gameplay', tool_name: 'Bash', tool_input: { command } }, roster, { tickets: {} })?.decision ?? 'pass';
  for (const c of ['git log -p', 'git log --patch', 'git log -p -5', 'git log -S rubric', 'git log -u', 'git diff', 'git diff HEAD~1', 'git diff HEAD~1 -- game', 'git diff -- .', 'git diff -- ./']) assert.equal(run(c), 'deny', c);
  for (const c of ['git status', 'git log --oneline -20', 'git log --stat', 'git diff --stat', 'git diff -- game/src', 'git diff --cached -- game/src/rules.js']) assert.equal(run(c), 'pass', c);
});
