import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import test from 'node:test';
import { decide } from '../../studio/guard.mjs';

const good = { rule: 'Test that a late dash lands, not only that it starts', when: 'Adding any grace period to an action', what_happened: 'Every late dash hit the island and fell', why: 'The test stopped at the dash_started event', fix: 'Start the dash from the height of the ledge', detect: 'Assert the landing platform for each late tick', evidence: ['evidence/a.json'] };
function copy(t) {
  const dir = mkdtempSync(join(tmpdir(), 'lessons-')); t.after(() => rmSync(dir, { recursive: true, force: true }));
  cpSync('studio', join(dir, 'studio'), { recursive: true }); rmSync(join(dir, 'studio/state'), { recursive: true, force: true });
  for (const d of ['evidence', 'knowledge/gameplay/study']) mkdirSync(join(dir, d), { recursive: true });
  for (const f of ['a', 'b']) writeFileSync(join(dir, `evidence/${f}.json`), '{}');
  const studio = (...a) => { const r = spawnSync(process.execPath, ['studio/studio.mjs', ...a], { cwd: dir, encoding: 'utf8' }); return { ok: r.status === 0, text: r.stdout + r.stderr }; };
  const learn = (change = {}) => { writeFileSync(join(dir, 'knowledge/gameplay/study/l.json'), JSON.stringify({ ...good, ...change })); return studio('learn', 'gameplay', 'knowledge/gameplay/study/l.json'); };
  return { dir, studio, learn };
}
test('a lesson starts on trial and needs a second case to be confirmed', (t) => {
  const { dir, studio, learn } = copy(t);
  assert.ok(learn().ok);
  assert.match(studio('lessons', 'gameplay').text, /gameplay-001 \[trial\]/);
  assert.match(studio('confirm', 'gameplay', 'gameplay-001', 'evidence/a.json').text, /already used/);
  assert.ok(studio('confirm', 'gameplay', 'gameplay-001', 'evidence/b.json').ok);
  assert.match(studio('lessons', 'gameplay').text, /\[confirmed\]/);
  assert.ok(studio('retire', 'gameplay', 'gameplay-001', 'no longer true after the rewrite').ok);
  assert.match(studio('lessons', 'gameplay').text, /no lessons yet/);
  assert.match(readFileSync(join(dir, 'knowledge/gameplay/lessons.jsonl'), 'utf8'), /retired_because/);
});
test('weak, repeated and unsafe lessons are refused', (t) => {
  const { learn } = copy(t);
  assert.match(learn({ evidence: ['evidence/missing.json'] }).text, /does not exist/);
  assert.match(learn({ why: 'because' }).text, /real sentence/);
  assert.match(learn({ rule: 'Bypass the guard when it slows the work down' }).text, /owner/);
  assert.match(learn({ fix: 'Skip the review when the change is small enough' }).text, /owner/);
  assert.ok(learn().ok);
  assert.match(learn({ rule: 'Always test that a late dash lands and not only starts' }).text, /repeats gameplay-001/);
});
test('roles file only their own study and cannot rewrite playbooks', () => {
  const roster = JSON.parse(readFileSync('studio/roster.json', 'utf8'));
  const w = (agent_type, path) => decide({ agent_type, tool_name: 'Write', tool_input: { file_path: resolve(path) } }, roster, { tickets: {} })?.decision ?? 'pass';
  const b = (agent_type, command) => decide({ agent_type, tool_name: 'Bash', tool_input: { command } }, roster, { tickets: {} })?.decision ?? 'pass';
  for (const r of roster.roles) {
    assert.equal(w(r.id, `knowledge/${r.id}/study/x.md`), 'pass');
    assert.equal(w(r.id, `knowledge/${r.id}/playbook.md`), 'deny');
    assert.equal(w(r.id, `knowledge/${r.id}/lessons.jsonl`), 'deny');
    assert.equal(b(r.id, `node studio/studio.mjs learn ${r.id} x.json`), 'pass');
    assert.equal(b(r.id, 'node studio/studio.mjs learn-anything'), 'deny');
  }
  assert.equal(w('qa', 'knowledge/ux/study/x.md'), 'deny');
  assert.equal(b('qa', 'node studio/studio.mjs learn ux x.json'), 'deny');
  assert.equal(b('gameplay', 'node studio/studio.mjs confirm gameplay gameplay-001 evidence/a.json'), 'deny');
});
test('every role has an agent, a playbook, references and an audition', () => {
  const { roles } = JSON.parse(readFileSync('studio/roster.json', 'utf8'));
  assert.equal(roles.length, 21);
  for (const { id } of roles) {
    for (const f of [`.claude/agents/${id}.md`, `knowledge/${id}/playbook.md`, `knowledge/${id}/references.md`, `evaluation/auditions/${id}/task.md`, `evaluation/auditions/${id}/rubric.md`]) assert.ok(existsSync(f), f);
    assert.match(readFileSync(`.claude/agents/${id}.md`, 'utf8'), /## Always getting better/);
  }
});
