// Kitewake's tools: whose file is broken, and what may be named with --own.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { engine, explain, exportStage, gather, host, limit, ownerOf, project, stage, tools, workspace } from '../../kitewake/tools/lib.mjs';

const tree = { base: tools, own: null };
// Printed by Godot 4.8 on 2026-12-25.
const IMPORT = `ERROR: Cannot open file 'res://sound/files/bell_tam.ogg'.
   at: load_from_file (modules/vorbis/audio_stream_ogg_vorbis.cpp:700)
ERROR: Error importing 'res://sound/files/bell_tam.ogg'.
   at: _reimport_file (editor/file_system/editor_file_system.cpp:3090)
`;
const PARSE = `SCRIPT ERROR: Parse Error: Expected expression after "=".
          at: GDScript::reload (res://ui/menu.gd:12)
ERROR: Failed to load script "res://ui/menu.gd" with error "Parse error".
   at: load (modules/gdscript/gdscript_resource_format.cpp:50)
`;

test('a file that cannot be imported is named once, with its folder and owner', () => {
  const lines = explain(IMPORT, tree).split('\n');
  assert.match(lines[0], /^BROKEN sound\/files\/bell_tam\.ogg, folder sound\/, owner audio: /);
  assert.equal(lines.filter((line) => line.startsWith('BROKEN')).length, 1);
  assert.match(lines.at(-1), /--own/);
});

test('a script that does not parse is named once, with its line', () => {
  const told = explain(PARSE, tree);
  assert.match(told, /^BROKEN ui\/menu\.gd:12, folder ui\/, owner ux: Parse Error: Expected expression/);
  assert.equal(told.split('\n').filter((line) => line.startsWith('BROKEN')).length, 1);
});

test('your own broken file is called yours', () => {
  assert.match(explain(PARSE, { base: tools, own: ['ui'] }), /owner ux \(in your --own\): /);
});

test('ordinary errors are not called broken files', () => {
  assert.equal(explain('ERROR: 4 resources still in use at exit (run with --verbose for details).\n', tree), '');
});

test('checks belong to the role of the folder they are about', () => {
  assert.deepEqual(ownerOf('tests/test_flights_play.gd'), ['tests/', 'levels']);
  assert.deepEqual(ownerOf('tests/drives/sound_flight.json'), ['tests/', 'audio']);
  assert.deepEqual(ownerOf('tests/run.gd'), ['tests/', 'architect']);
  assert.deepEqual(ownerOf('project.godot'), ['project.godot', 'architect']);
});

test('a folder inside another one may have its own role', () => {
  assert.deepEqual(ownerOf('look/kite_model.gd'), ['look/', 'art']);
  assert.deepEqual(ownerOf('look/effects/bolts.gd'), ['look/effects/', 'effects']);
  assert.deepEqual(ownerOf('look/effects.tscn'), ['look/effects.tscn', 'effects']);
  assert.deepEqual(ownerOf('props/bell.glb'), ['props/', 'props']);
  assert.deepEqual(ownerOf('tests/test_effects_scene.gd'), ['tests/', 'effects']);
  assert.deepEqual(ownerOf('tests/test_props_models.gd'), ['tests/', 'props']);
  assert.deepEqual(ownerOf('new_folder/a.gd'), ['new_folder/', 'nobody yet']);
});

test('--own takes a role\'s files, and not those of a role inside its folder', () => {
  const mine = (own, path) => explain(PARSE.replaceAll('ui/menu.gd', path), { base: tools, own: [own] }).includes('(in your --own)');
  assert.ok(mine('look', 'look/kite_model.gd'));
  assert.ok(!mine('look', 'look/effects/bolts.gd'));
  assert.ok(!mine('look', 'look/effects.tscn'));
  for (const path of ['look/effects/bolts.gd', 'look/effects.tscn', 'tests/test_effects_scene.gd']) assert.ok(mine('look/effects', path), path);
  assert.ok(!mine('look/effects', 'look/kite_model.gd'));
  assert.ok(mine('props', 'tests/test_props_models.gd'));
});

test('--own takes a role\'s folder before its first file is there', () => {
  for (const name of ['kitewake/props', 'props']) {
    const ws = workspace(name);
    assert.deepEqual(ws.own, ['props']);
    assert.ok(gather(ws).has('project.godot'));
  }
});

test('--own refuses what is not in kitewake/', () => {
  for (const wrong of ['kitewake/no_such_folder', '../game', 'kitewake']) {
    const run = spawnSync(process.execPath, [join(project, 'tools', 'test.mjs'), '--own', wrong], { encoding: 'utf8' });
    assert.equal(run.status, 1, wrong);
    assert.match(run.stderr, /--own: there is no/, wrong);
  }
});

// With the real Godot: it marks a failed import and then leaves that file out without a word.
test('a half-saved sound is reported, and works once it is saved', { skip: !engine() && 'no Godot here' }, async () => {
  const base = mkdtempSync(join(tmpdir(), 'kitewake-'));
  const ws = { base, own: null };
  const sound = readFileSync(join(project, 'sound', 'files', 'pilot_jory.ogg'));
  const pack = join(base, 'out', 'check.pck');
  const build = (bytes) => exportStage(stage(ws, 'release', new Map([
    ['project.godot', Buffer.from('config_version=5\n\n[application]\n\nconfig/name="Check"\n')],
    ['export_presets.cfg', readFileSync(join(project, 'export_presets.cfg'))],
    ['bell.ogg', bytes],
  ])), host, 'pack', pack);
  try {
    const half = sound.subarray(0, 10);
    assert.match((await build(half)).join('\n'), /bell\.ogg/, 'half saved');
    assert.deepEqual(await build(sound), [], 'saved');
    assert.ok(readFileSync(pack).includes('.godot/imported/bell.ogg-'), 'the sound is in the pack');
  } finally {
    rmSync(base, { recursive: true, force: true });
  }
});

test('never more than two at a time', async () => {
  const run = limit(2);
  let now = 0;
  let most = 0;
  await Promise.all([1, 2, 3, 4, 5].map(() => run(async () => {
    most = Math.max(most, ++now);
    await new Promise((done) => { setTimeout(done, 5); });
    now--;
  })));
  assert.equal(most, 2);
});
