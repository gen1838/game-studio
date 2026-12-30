// node kitewake/tools/test.mjs [--own <folder>[,<folder>]] [--only <part of a name>[,...]]
// Everything: every function in tests/test_*.gd, then "driver" (the same drive twice, an unknown action,
// a script error), "release" (a release pack without a trace of the driver) and "tools" (line ends, room on the disk).
// Two at a time. --only takes parts of "test_core.gd:test_rules", "driver", "release" or "tools". Ends with 0 only if all passed.
import { existsSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { cut, cutSound, firstAfterSheet, openFilm } from './avi.mjs';
import { filmCopy } from './film_copy.mjs';
import { engine, explain, exportStage, gather, host, limit, needEngine, option, place, program, project, runGame, sameEnds, stage, sweep, takeTurn, testProgram, tooFull, tools, use, workspace } from './lib.mjs';

const args = process.argv.slice(2);
const ws = workspace(option(args, '--own'));
const only = option(args, '--only') ?? args[0] ?? '';
const wanted = (name) => !only || only.split(',').some((part) => part && name.includes(part));
const work = join(ws.base, 'test', String(process.pid));
const needles = ['test_driver', 'core/driver', 'res://tests', '--drive=', '--film=', 'fail_on_purpose'];
const PART = 8000; // ms that one process should last

let passed = 0;
let failed = 0;
const said = new Set();
const say = (text) => { if (text && !said.has(text)) { said.add(text); console.log(text); } };
const check = (good, what, detail = '') => {
  if (good) passed++;
  else { failed++; say(`FAIL ${what}${detail ? `\n     ${detail}` : ''}`); }
};
const times = [];
const timed = async (name, work) => {
  const start = Date.now();
  try { return await work(); } finally { times.push([name, Date.now() - start]); }
};
const tail = (text, lines) => text.trim().split('\n').slice(-lines).join('\n     ');

await needEngine();
const start = Date.now();
const letGo = await takeTurn(ws);
// What an earlier run left behind because it was stopped.
mkdirSync(work, { recursive: true });
for (const name of readdirSync(join(ws.base, 'test'))) {
  try { process.kill(Number(name), 0); } catch (error) { if (error.code !== 'EPERM') rmSync(join(ws.base, 'test', name), { recursive: true, force: true }); }
}
const files = gather(ws);
const test = await testProgram(ws, files);
if (ws.own) letGo();
console.log(`${test.id}, ${ws.own ? `the last commit with your ${ws.own.join(', ')}` : 'the working tree'}, ready after ${((Date.now() - start) / 1000).toFixed(1)} s`);

const timesFile = join(tools, 'test-times.json');
const known = existsSync(timesFile) ? JSON.parse(readFileSync(timesFile, 'utf8')) : {};
const heavy = limit(2);
const jobs = [];

// The functions in tests/, cut into processes of about eight seconds.
const names = [...files].flatMap(([path, bytes]) => {
  const file = path.match(/^tests\/(test_\w+\.gd)$/)?.[1];
  return file ? [...bytes.toString().matchAll(/^func (test_\w+)\(/gm)].map(([, name]) => `${file}:${name}`) : [];
}).filter(wanted);
// Functions called test_drawn_... need a window: without one nothing is drawn, and no material can be wrong.
const drawn = names.filter((name) => name.includes(':test_drawn_'));
for (const name of drawn) jobs.push({ time: known[name] ?? 20000, run: () => heavy(() => units([name], join(work, `home-${name.split(':')[1]}`), true)) });
const parts = [];
for (const name of names.filter((name) => !drawn.includes(name))) {
  const time = known[name] ?? 1500;
  if (!parts.length || parts.at(-1).time + time > PART) parts.push({ time: 0, names: [] });
  parts.at(-1).time += time;
  parts.at(-1).names.push(name);
}
for (const [i, part] of parts.entries()) jobs.push({ time: part.time, run: () => heavy(() => units(part.names, join(work, `home-${i}`))) });
if (wanted('driver')) jobs.push({ time: 6000, run: driver });
if (wanted('tools')) jobs.push({ time: 0, run: async () => toolsThemselves() });
if (wanted('release')) jobs.push({ time: 12000, run: release });
if (!jobs.length) check(false, `no check has "${only}" in its name`);
await Promise.all(jobs.sort((a, b) => b.time - a.time).map((job) => job.run()));

letGo();
if (!failed) rmSync(work, { recursive: true, force: true });
const measured = Object.fromEntries(times.filter(([name]) => name.includes(':')));
writeFileSync(`${timesFile}.${process.pid}`, JSON.stringify({ ...known, ...measured }));
renameSync(`${timesFile}.${process.pid}`, timesFile);
console.log(`slowest: ${times.sort((a, b) => b[1] - a[1]).slice(0, 5).map(([name, time]) => `${name} ${(time / 1000).toFixed(1)} s`).join(', ')}`);
console.log(`${failed ? `${failed} FAILED, ${passed} passed` : `all ${passed} passed`} in ${((Date.now() - start) / 1000).toFixed(0)} s`);
process.exit(failed ? 1 : 0);

async function units(list, home, window = false) {
  // Physics keeps its 60 ticks. Only every fourth has a picture, which makes long flights twice as quick.
  const run = await runGame(ws, test.exe, ['--', `--check=${list.join(',')}`], { home, window, size: '640x360', fps: 15 });
  const lines = run.text.split(/\r?\n/);
  say(explain(run.text, ws));
  if (window) say(lines.filter((line) => line.startsWith('PICTURE ')).join('\n'));
  // A failure is one FAIL line and the indented lines below it.
  lines.forEach((line, i) => {
    if (!line.startsWith('FAIL ')) return;
    const end = lines.findIndex((next, j) => j > i && !next.startsWith('     '));
    say(lines.slice(i, end < 0 ? undefined : end).join('\n'));
    if (line.startsWith('FAIL start')) failed++;
  });
  const done = new Map(lines.map((line) => line.match(/^TIME (\d+) (\S+) (ok|FAIL)$/)).filter(Boolean).map(([, time, name, how]) => [name, { time: Number(time), how }]));
  for (const name of list) {
    const result = done.get(name);
    if (result) times.push([name, result.time]);
    if (result?.how === 'ok') passed++;
    else failed++;
    if (!result && !lines.some((line) => line.startsWith(`FAIL ${name.split(':')[0]} does not load`))) say(`FAIL ${name} did not finish\n     ${tail(run.text, run.text.includes('handle_crash: ') ? 30 : 4)}`);
  }
}

async function play(name, more) {
  const out = join(work, `${name}.jsonl`);
  const file = join(work, `${name}.json`);
  writeFileSync(file, JSON.stringify({ flight: 'first_flight', seed: 5, seconds: 6, log_every: 6, out, ...more }));
  const run = await heavy(() => timed(`driver ${name}`, () => runGame(ws, test.exe, ['--', `--drive=${file}`], { home: join(work, `home-${name}`) })));
  const text = existsSync(out) ? readFileSync(out, 'utf8') : '';
  return { ...run, log: text, lines: text.trim().split('\n').filter(Boolean).map((line) => JSON.parse(line)) };
}

async function driver() {
  const drive = {
    place: { position: [0, 200, 0], yaw: 90, speed: 30 },
    inputs: [{ from: 1, to: 2, steer: [0, -1] }, { from: 3, to: 3.1, action: 'bell' }, { from: 4, to: 4.1, action: 'pause' }, { from: 5, to: 5.1, action: 'pause' }],
  };
  const [one, two, title, wrong, broken] = await Promise.all([
    play('one', drive), play('two', drive), play('title', { flight: '', seconds: 0.5 }),
    play('wrong', { seconds: 1, inputs: [{ from: 0, to: 1, action: 'no_such_action' }] }),
    play('broken', { seconds: 1, fail_on_purpose: true }),
  ]);
  const player = (t) => one.lines.find((line) => line.t === t && line.kites)?.kites.find((kite) => kite.id === 'player');
  const event = (name) => one.lines.filter((line) => line.event === name);
  say(explain(one.text, ws));
  check(one.code === 0, 'driver: a clean drive ends with 0', one.errors.join('\n     ') || tail(one.text, 5));
  check(one.log !== '' && one.log === two.log, 'driver: the same drive twice gives the same log');
  check(player(0)?.position[0] > 0 && Math.abs(player(0).position[2]) < player(0).position[0], 'driver: placed at yaw 90, the kite flies along +X', JSON.stringify(player(0)));
  check(player(2)?.height < player(1)?.height - 3, 'driver: steer [0, -1] dives', `${player(1)?.height} to ${player(2)?.height}`);
  const rings = event('bell_rung').filter((line) => line.data.kite === 'player').map((line) => line.t).join();
  check(rings === '3', 'driver: one press of the bell at 3 s rings it once, at 3 s', `rung at: ${rings}`);
  const phases = event('phase_changed').map((line) => `${line.t} ${line.data.to}`).join(', ');
  check(phases === '0 flying, 4 paused, 5 flying', 'driver: pause and resume by the same action', phases);
  check(player(4.2) && player(4.2).position.join() === player(4.8)?.position.join(), 'driver: nothing moves while paused');
  check(one.lines.at(-1)?.end === true && one.lines.at(-1).errors === 0, 'driver: the log ends with a summary without errors', JSON.stringify(one.lines.at(-1)));
  check(title.code === 0 && !title.errors.length, 'driver: Game.quit at the title, with music playing, leaves nothing in use', title.errors.join('\n     '));
  check(wrong.code === 1, 'driver: an unknown action ends with 1');
  check(broken.code === 1 && broken.lines.some((line) => line.error), 'driver: a script error is logged and ends with 1', tail(broken.text, 5));
}

function toolsThemselves() {
  // The engine names its stored shaders after their text, so a carriage return would change all the names.
  const shaders = [...files].filter(([path]) => /\.gdshader(inc)?$/.test(path));
  check(shaders.length > 10 && shaders.every(([, bytes]) => !bytes.includes(13)), 'tools: no shader is packed with a carriage return');
  check(shaders.every(([path, bytes]) => sameEnds(path, Buffer.from(bytes.toString().replaceAll('\n', '\r\n'))).equals(bytes)), 'tools: a shader that git gave Windows line ends is packed as before');
  const runs = join(work, 'sweep');
  const long = new Date(Date.now() - 3 * 3600_000);
  for (const name of ['old', 'old-but-needed', 'new']) {
    if (name === 'old-but-needed') use(join(runs, name));
    else mkdirSync(join(runs, name), { recursive: true });
    if (name !== 'new') utimesSync(join(runs, name), long, long);
  }
  sweep([runs, join(work, 'not-there')]);
  check(readdirSync(runs).sort().join() === 'new,old-but-needed', 'tools: only a program unused for two hours is removed', readdirSync(runs).join());
  films();
  noRealKites();
  check(tooFull(1.4 * 1024 ** 3).includes('only 1.4 GB are free') && tooFull(1.6 * 1024 ** 3) === '', 'tools: stop below 1.5 GB of room');
}

// A film is cut where the sheet goes away, with the sound that belongs to its pictures. The "raw film" is written by cut() itself.
function films() {
  const jpeg = (n) => Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xc0, 0, 17, 8, 0, 4, 0, 8, 3]), Buffer.alloc(n + 20, n)]);
  const format = Buffer.from([1, 0, 2, 0, 0x80, 0xbb, 0, 0, 0, 0xdc, 5, 0, 8, 0, 32, 0]);
  const pictures = [...Array(5).fill(jpeg(3)), ...Array(30).fill(jpeg(1)), ...[2, 4, 5, 6].map(jpeg)];
  const made = { format, pictures: pictures.map((bytes) => ({ size: bytes.length, sound: { size: 8 } })), picture: (i) => pictures[i], sound: (i) => Buffer.alloc(8, i) };
  const [raw, avi, wav] = ['raw.avi', 'cut.avi', 'cut.wav'].map((name) => join(work, name));
  cut(made, 0, pictures.length, 60, raw);
  const film = openFilm(raw);
  const first = firstAfterSheet(film);
  cut(film, first, 3, 60, avi);
  cutSound(film, first, 3, wav);
  const [twice, most] = [20 * Math.log10(2), 60].map((gain) => {
    cutSound(film, first, 3, join(work, 'loud.wav'), gain);
    return readFileSync(join(work, 'loud.wav')).readIntLE(44, 3);
  });
  film.close();
  const done = openFilm(avi);
  check(first === 35 && done.pictures.length === 3 && done.picture(0).equals(pictures[35]) && done.picture(2).equals(pictures[37]), 'tools: a film begins with the first picture after the sheet', `${first}, ${done.pictures.length} pictures`);
  check(done.sound(1)[0] === 36 && readFileSync(wav).subarray(-18).equals(Buffer.concat([35, 36, 37].map((i) => Buffer.alloc(6, i)))) && readFileSync(wav).readUInt16LE(34) === 24, 'tools: the sound is cut with the pictures and has 24 bits');
  check(Math.abs(twice - 0x232323 * 2) < 3 && most === 2 ** 23 - 1, 'tools: a film is made louder without turning over', `${twice}, ${most}`);
  done.close();
}

// Decision D60: nothing of Tam, a real kite or a person's name is in the copy that is filmed.
function noRealKites() {
  const grey = join(project, 'tools', 'film');
  let copy;
  try { copy = filmCopy(files, grey); } catch (error) { return check(false, 'tools: the film copy can be made', error.message); }
  const real = [...files].filter(([path]) => /^(look\/models\/.*\.glb|faces\/.*\.png)$/.test(path));
  check(real.length > 4 && real.every(([path, bytes]) => !copy.get(path)?.equals(bytes)), 'tools: no real model or portrait is in the film copy');
  const names = JSON.parse(copy.get('story/names.json'));
  check(names.tam === 'the pilot' && names.barnaby === 'the rival' && names.ladle === 'Ladle', 'tools: people have no names in the film copy, islands have');
  let said = '';
  try { filmCopy(files, work); } catch (error) { said = error.message; }
  check(said.includes('is missing'), 'tools: no film without the grey kites');
}

async function release() {
  const pack = join(work, 'release', 'Kitewake.pck');
  const errors = await heavy(() => timed('release export', async () => {
    const done = await takeTurn(ws, 'release');
    try { return await exportStage(stage(ws, 'release', files), host, 'pack', pack); } finally { done(); }
  }));
  check(!errors.length, 'release: exports without errors', errors.join('\n     '));
  // The same search must find the driver in the test pack, or it proves nothing.
  const [inTest, inRelease] = [traces(test.pack), traces(pack)];
  check(inTest.length === needles.length, 'release: the search finds the driver where it is', `found only: ${inTest.join(', ')}`);
  check(inRelease.length === 0, 'release: no trace of the driver or the checks', `found: ${inRelease.join(', ')}`);
  const exe = join(work, 'release', program('Kitewake'));
  place(engine().template(host, 'release'), exe);
  const out = join(work, 'must-not-exist.jsonl');
  writeFileSync(join(work, 'release.json'), JSON.stringify({ seconds: 1, out }));
  const begin = (...more) => heavy(() => runGame(ws, exe, ['--quit-after', '30', ...more, '--', `--drive=${join(work, 'release.json')}`], { home: join(work, 'home-release') }));
  const run = await begin();
  // --quit-after stops the engine without Game.quit, so music that plays is still in use then, and only
  // then. That alone is no fault: the driver part checks Game.quit. Anything else in use is one.
  const inUse = (line) => /^ERROR: \d+ resources? still in use at exit/.test(line);
  const kept = run.errors.some(inUse)
    ? [...new Set((await begin('--verbose')).text.split(/\r?\n/).filter((line) => line.includes('Resource still in use: ')))] : [];
  const onlySound = kept.length > 0 && kept.every((line) => line.includes('still in use: res://sound/files/'));
  const errors2 = run.errors.filter((line) => !(onlySound && inUse(line)));
  check(run.code === 0 && !errors2.length && !existsSync(out), 'release: starts, and ignores --drive', [`code ${run.code}`, ...errors2, ...kept].join('\n     '));
}

// Paths are plain text in a pack. Names and texts inside scripts are UTF-32 with every byte XOR 0xb6.
function traces(file) {
  const bytes = readFileSync(file);
  return needles.filter((text) => {
    const wide = Buffer.alloc(text.length * 4);
    [...text].forEach((letter, i) => wide.writeUInt32LE(letter.charCodeAt(0), i * 4));
    return bytes.includes(text) || bytes.includes(wide.map((byte) => byte ^ 0xb6));
  });
}
