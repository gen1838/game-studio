// node kitewake/tools/test.mjs [part of a test file's name]
// Without a name: every tests/test_*.gd, then the driver (same drive twice, an unknown action, a script
// error), then a release pack that must hold no trace of the driver. Ends with 0 only if all passed.
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { engine, exportStage, host, needEngine, place, program, runGame, stage, testProgram, tools, withLock } from './lib.mjs';

const part = process.argv[2] ?? '';
const work = join(tools, 'test');
const needles = ['test_driver', 'core/driver', 'res://tests', '--drive=', 'fail_on_purpose'];
let failed = 0;
const check = (good, what, detail = '') => {
  if (!good) failed++;
  if (!good || !part) console.log(`${good ? 'pass' : 'FAIL'} ${what}${good || !detail ? '' : `\n     ${detail}`}`);
};

await needEngine();
const start = Date.now();
withLock(() => {
  rmSync(work, { recursive: true, force: true });
  mkdirSync(work, { recursive: true });
  const test = testProgram();
  const units = runGame(test.exe, ['--', `--check=${part}`]);
  console.log(units.text.split('\n').filter((line) => /^(FAIL|CHECKS| {5}\S)/.test(line)).join('\n'));
  check(units.code === 0 && /^CHECKS /m.test(units.text), 'checks in tests/', /^CHECKS /m.test(units.text) ? 'see above' : units.text.trim().split('\n').slice(-8).join('\n     '));
  if (part) return;

  const play = (name, more) => {
    const out = join(work, `${name}.jsonl`);
    const file = join(work, `${name}.json`);
    writeFileSync(file, JSON.stringify({ flight: 'first_flight', seed: 5, seconds: 6, log_every: 6, out, ...more }));
    const run = runGame(test.exe, ['--', `--drive=${file}`]);
    const text = existsSync(out) ? readFileSync(out, 'utf8') : '';
    return { ...run, text, printed: run.text, lines: text.trim().split('\n').filter(Boolean).map((line) => JSON.parse(line)) };
  };
  const drive = {
    place: { position: [0, 200, 0], yaw: 90, speed: 30 },
    inputs: [{ from: 1, to: 2, steer: [0, -1] }, { from: 3, to: 3.1, action: 'bell' }, { from: 4, to: 4.1, action: 'pause' }, { from: 5, to: 5.1, action: 'pause' }],
  };
  const one = play('one', drive);
  const two = play('two', drive);
  const player = (t) => one.lines.find((line) => line.t === t && line.kites)?.kites.find((kite) => kite.id === 'player');
  const event = (name) => one.lines.filter((line) => line.event === name);
  check(one.code === 0, 'driver: a clean drive ends with 0', one.errors.join('\n     ') || one.printed.trim().split('\n').slice(-5).join('\n     '));
  check(one.text !== '' && one.text === two.text, 'driver: the same drive twice gives the same log');
  check(player(0)?.position[0] > 0 && Math.abs(player(0).position[2]) < player(0).position[0],'driver: placed at yaw 90, the kite flies along +X', JSON.stringify(player(0)));
  check(player(2)?.height < player(1)?.height - 3, 'driver: steer [0, -1] dives', `${player(1)?.height} to ${player(2)?.height}`);
  const rings = event('bell_rung').filter((line) => line.data.kite === 'player').map((line) => line.t).join();
  check(rings === '3', 'driver: one press of the bell at 3 s rings it once, at 3 s', `rung at: ${rings}`);
  const phases = event('phase_changed').map((line) => `${line.t} ${line.data.to}`).join(', ');
  check(phases === '0 flying, 4 paused, 5 flying', 'game: pause and resume by the same action', phases);
  check(player(4.2)?.position.join() === player(4.8)?.position.join(), 'game: nothing moves while paused');
  check(one.lines.at(-1)?.end === true && one.lines.at(-1).errors === 0, 'driver: the log ends with a summary');
  check(play('wrong', { seconds: 1, inputs: [{ from: 0, to: 1, action: 'no_such_action' }] }).code === 1, 'driver: an unknown action ends with 1');
  const broken = play('broken', { seconds: 1, fail_on_purpose: true });
  check(broken.code === 1 && broken.lines.some((line) => line.error), 'driver: a script error is logged and ends with 1', broken.printed.trim().split('\n').slice(-5).join('\n     '));

  // The same search must find the driver in the test pack, or it proves nothing.
  const staged = stage('release');
  const pack = join(work, 'release', 'Kitewake.pck');
  const errors = exportStage(staged, host, 'pack', pack);
  check(!errors.length, 'release: exports without errors', errors.join('\n     '));
  const inTest = traces(test.pack);
  const inRelease = traces(pack);
  check(inTest.length === needles.length, 'release: the search finds the driver where it is', `found only: ${inTest.join(', ')}`);
  check(inRelease.length === 0, 'release: no trace of the driver or the checks', `found: ${inRelease.join(', ')}`);
  const exe = join(work, 'release', program('Kitewake'));
  place(engine().template(host, 'release'), exe);
  const out = join(work, 'must-not-exist.jsonl');
  writeFileSync(join(work, 'release.json'), JSON.stringify({ seconds: 1, out }));
  const run = runGame(exe, ['--quit-after', '30', '--', `--drive=${join(work, 'release.json')}`]);
  check(run.code === 0 && !run.errors.length && !existsSync(out), 'release: starts, and ignores --drive', `code ${run.code} ${run.errors.join(' ')}`);
});
console.log(`${failed ? `${failed} FAILED` : 'all passed'} in ${((Date.now() - start) / 1000).toFixed(0)} s`);
process.exit(failed ? 1 : 0);

// Paths are plain text in a pack. Names and texts inside scripts are UTF-32 with every byte XOR 0xb6.
function traces(file) {
  const bytes = readFileSync(file);
  return needles.filter((text) => {
    const wide = Buffer.alloc(text.length * 4);
    [...text].forEach((letter, i) => wide.writeUInt32LE(letter.charCodeAt(0), i * 4));
    return bytes.includes(text) || bytes.includes(wide.map((byte) => byte ^ 0xb6));
  });
}
