// node kitewake/tools/film.mjs --list <films.json> --out <folder> [--only <name, or a part of names>[,...]] [--own <folder>[,<folder>]] [--look | --level] [--again]
// The game films itself: 60 pictures a second, each one drawn however long it takes. For each film
//   <name>-<size>.mp4 (H.264, 50 Mb a second, with wind and effects but no music), <name>-<size>.jpg from its middle,
//   <name>-mix.wav, -wind.wav, -effects.wav and -music.wav (48 kHz, 24 bits, as long as the film, never a voice)
// and clips.csv, the list for whoever edits.
// Without the program ffmpeg (in the PATH or KITEWAKE_FFMPEG) the film stays an .avi, which editing programs read too.
// A film is made in a folder of its own in there, .part-<name>, and comes out when all of it is finished. Asked again, finished films
// are left out unless their entry or camera has changed; --again makes them once more. So a night can be stopped at any time.
// --look gives only three pictures of each film, <name>-<size>-1.jpg to -3.jpg: quick, to judge the camera before a night's work.
// --level draws nothing and says how loud each film would be with the present GAIN.
// A film in the list: {"name", "where", "action", "flight", "from", "to", "camera", "size", "signs"}
//   where: the place in words. action: the second at which it happens, counted like from and to. "early": false: finished work.
//   from, to: seconds since the flight began; they go on after a fall. camera: one of tools/cameras.json, with "look": {...}
//   changing some of its numbers, and "upright" in it only for upright films. size: one or a list, both "1920x1080" and "1080x1920" if you say
//   nothing. An upright film is framed anew and not cropped.
//   who: "stand_in", a plain grey test kite with a faceless dummy, which is what you get, or "eyes", the view through the
//   pilot's eyes, with nothing of kite and pilot and without a "camera". The real ones never show, see film_copy.mjs.
//   pilot: "own" (the scripted player who finishes this flight in the checks), "beginner", "expert", "clumsy" or "attack" (straight at the rival); or path: a path
//   as in flights/racer.gd. drive: a file as for shot.mjs, in place of flight. Also step, place (as a drive's), seed.
//   warm: false hides the golden signs of warm air, for a film about something else.
//   test, in place of flight: "<file>.gd:<function>" in tests/ that flies by itself. over: a folder laid over the copy of the
//   game, for things that are not in it. with: its environment variables. Paths start at the list's folder.
// node kitewake/tools/film.mjs --scout <flight> [--to 60] [--pilot own]: films nothing and says what happens in which second.
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, statfsSync, writeFileSync } from 'node:fs';
import { availableParallelism } from 'node:os';
import { dirname, join, relative, resolve } from 'node:path';
import { cut, cutSound, firstAfterSheet, openFilm, sizeOf } from './avi.mjs';
import { filmCopy } from './film_copy.mjs';
import { explain, fail, gather, needEngine, option, project, runGame, sameEnds, takeTurn, testProgram, workspace } from './lib.mjs';

const RATE = 60;
const PICTURE = 1.2e6; // bytes of a full HD picture, on the safe side
const SOUNDS = ['mix', 'effects', 'wind', 'music'];
// Decibels added to every sound of every film, so that they match and the loudest of them peaks at -3. --level measures them.
const GAIN = 0;
const PILOTS = ['own', 'beginner', 'expert', 'clumsy', 'attack'];
const args = process.argv.slice(2);
const ws = workspace(option(args, '--own'));
const cameras = JSON.parse(readFileSync(join(project, 'tools', 'cameras.json'), 'utf8'));
const [list, out, only, scout] = ['--list', '--out', '--only', '--scout'].map((name) => option(args, name));
const look = args.includes('--look') && Boolean(args.splice(args.indexOf('--look'), 1));
const level = args.includes('--level') && Boolean(args.splice(args.indexOf('--level'), 1));
const again = args.includes('--again') && Boolean(args.splice(args.indexOf('--again'), 1));
const [to, pilot] = [Number(option(args, '--to') ?? 60), option(args, '--pilot') ?? 'own'];
if (args.length || !(scout || (list && out))) fail('Usage: node kitewake/tools/film.mjs --list <films.json> --out <folder> [--only <name>] [--own <folder>] [--look | --level] [--again], or --scout <flight> [--to 60] [--pilot own]');

// What is wrong is said before the first film, not in the middle of the night.
const all = scout ? [] : JSON.parse(readFileSync(resolve(list), 'utf8')).map((wish) => {
  const bad = (why) => fail(`${wish.name ?? JSON.stringify(wish)}: ${why}`);
  const known = ['name', 'note', 'where', 'action', 'early', 'who', 'flight', 'drive', 'from', 'to', 'camera', 'look', 'size', 'signs', 'warm', 'pilot', 'path', 'step', 'place', 'seed', 'test', 'over', 'with'];
  const strange = Object.keys(wish).find((key) => !known.includes(key));
  if (strange) bad(`no field is called "${strange}"`);
  if (!/^[\w-]+$/.test(wish.name ?? '')) bad('it needs a "name" of letters, digits, - and _');
  if (['flight', 'drive', 'test'].filter((key) => wish[key]).length !== 1) bad('name a flight, a drive or a test');
  if (wish.test && !/^test_\w+\.gd:test_\w+$/.test(wish.test)) bad('"test" is like "test_flights_x.gd:test_film"');
  if (wish.flight && ![join(project, 'flights'), ...(wish.over ? [resolve(dirname(resolve(list)), wish.over, 'flights')] : [])].some((folder) => existsSync(join(folder, `${wish.flight}.json`)))) bad(`there is no flight ${wish.flight}`);
  if (!(wish.from >= 0 && wish.to > wish.from)) bad('"from" and "to" are seconds, "to" after "from"');
  if (!wish.where) bad('it needs a "where", the place in words');
  if (!(wish.action >= wish.from && wish.action <= wish.to)) bad('"action" is the second at which it happens, between "from" and "to"');
  if (!PILOTS.includes(wish.pilot ?? 'own')) bad(`no pilot is called ${wish.pilot}: ${PILOTS.join(', ')}`);
  if (!cameras[wish.camera ?? 'follow']) bad(`no camera is called ${wish.camera}: ${Object.keys(cameras).join(', ')}`);
  if (!['stand_in', 'eyes'].includes(wish.who ?? 'stand_in')) bad(`"who" is "stand_in" or "eyes", not "${wish.who}"`);
  if (wish.who === 'eyes' ? wish.camera : wish.camera === 'eyes') bad('"who": "eyes" is a view of its own, without a "camera"');
  const sizes = [wish.size ?? ['1920x1080', '1080x1920']].flat();
  if (!sizes.length || !sizes.every((size) => /^\d*[02468]x\d*[02468]$/.test(size))) bad(`size is like 1920x1080, with even numbers, not ${sizes}`);
  const { upright, ...camera } = cameras[wish.who === 'eyes' ? 'eyes' : wish.camera ?? 'follow'];
  const { note, look: { upright: standing, ...look } = {}, size, with: told = {}, ...rest } = wish;
  const here = (path) => resolve(dirname(resolve(list)), path);
  return { ...rest, over: wish.over && here(wish.over), told: Object.fromEntries(Object.entries(told).map(([key, value]) => [key, /^\.\.?\//.test(value) ? here(value) : String(value)])), who: wish.who ?? 'stand_in', drive: wish.drive && JSON.parse(readFileSync(resolve(dirname(list), wish.drive), 'utf8')), early: wish.early ?? true, signs: Boolean(wish.signs), sizes: sizes.map((each) => each.split('x').map(Number)), cameras: [{ ...camera, ...look }, { ...camera, ...upright, ...look, ...standing }] };
});
const folder = resolve(out ?? '.');
const [doneList, clips] = ['done.json', 'clips.csv'].map((name) => join(folder, name));
const done = !scout && existsSync(doneList) ? JSON.parse(readFileSync(doneList, 'utf8')) : {};
const asked = all.filter(({ name }) => !only || only.split(',').some((part) => all.some((film) => film.name === part) ? name === part : name.includes(part)));
const films = asked.filter((film) => {
  const finished = !look && !level && !again && done[film.name] === JSON.stringify(film) && [...film.sizes.map((size) => `${size.join('x')}.mp4`), ...SOUNDS.map((sound) => `${sound}.wav`)].every((end) => existsSync(join(folder, `${film.name}-${end}`)));
  if (finished) console.log(`${film.name} is finished`);
  return !finished;
});
const twice = all.find(({ name }, i) => all.findIndex((other) => other.name === name) !== i);
if (twice) fail(`Two films are called ${twice.name}`);
if (!scout && !asked.length) fail(`No film has "${only}" in its name`);
if (!scout && !films.length) process.exit(0);

const coder = process.env.KITEWAKE_FFMPEG ?? 'ffmpeg';
const coded = spawnSync(coder, ['-version']).status === 0;
await needEngine();
const letGo = await takeTurn(ws);
const sources = gather(ws);
// A program for the game as it is, and one more for each folder laid over it.
const programs = new Map();
if (scout) programs.set(undefined, await testProgram(ws, sources));
for (const over of new Set(films.map((film) => film.over))) {
  if (over && !existsSync(over)) continue;
  const copy = new Map(sources);
  if (over) for (const entry of readdirSync(over, { withFileTypes: true, recursive: true })) {
    if (!entry.isFile()) continue;
    const path = relative(over, join(entry.parentPath, entry.name)).replaceAll('\\', '/');
    copy.set(path, sameEnds(path, readFileSync(join(entry.parentPath, entry.name))));
  }
  let grey;
  try { grey = filmCopy(copy, join(project, 'tools', 'film')); } catch (error) { fail(error.message); }
  programs.set(over, await testProgram(ws, grey));
}
if (ws.own) letGo();
const home = join(ws.base, 'home-film');

if (scout) {
  const wish = join(ws.base, 'scout.json');
  writeFileSync(wish, JSON.stringify({ scout: true, flight: scout, pilot, to }));
  const run = await runGame(ws, programs.get(undefined).exe, ['--', `--film=${wish}`], { home, timeout: 600_000 });
  console.log(run.text.split(/\r?\n/).filter((line) => line.startsWith('SCOUT ')).map((line) => line.slice(6)).join('\n'));
  if (!run.text.includes('FILM done')) console.log(run.text.trim().split('\n').slice(-6).join('\n'));
  letGo();
  process.exit(0);
}

mkdirSync(folder, { recursive: true });
if (!coded) console.log('There is no ffmpeg here: the films stay .avi.');

// The size must stand beside the program before it starts. The window may be small: the picture inside has the film's own
// size, so an upright film needs no upright screen. Only signs in a wide film need the whole window, to be as large as in the game.
function settings(film, size, sound) {
  const whole = film.signs && sound === 'mix' && size[0] >= size[1];
  const text = ['[display]', `window/size/viewport_width=${size[0]}`, `window/size/viewport_height=${size[1]}`, `window/size/borderless=${whole}`,
    `window/stretch/mode="${whole ? 'canvas_items' : 'viewport'}"`, 'window/stretch/aspect="ignore"', `window/stretch/scale=${whole ? size[1] / 720 : 1}`, ''].join('\n');
  return { text, window: size.map((side) => whole ? side : Math.max(160, Math.round(side / 2))).join('x') };
}

// One run of the flight. Gives { taken, first, count } or { why }.
async function take(film, size, sound, raw) {
  const wish = join(dirname(raw), 'wish.json');
  // Runs for a sound draw no world, and their pictures are thrown away.
  const shown = sound === 'mix' && !level ? size : [320, 180];
  const { cameras: looks, told, over, ...rest } = film;
  Object.assign(process.env, told);
  writeFileSync(wish, JSON.stringify({ ...rest, camera: looks[size[1] > size[0] ? 1 : 0], size: shown, sound, ...(level ? { blind: true, signs: false } : {}), ...(look ? { stills: stills(film) } : {}) }));
  const { exe } = programs.get(over);
  const beside = join(dirname(exe), 'override.cfg');
  const { text, window: small } = settings(level ? { ...film, signs: false } : film, shown, sound);
  writeFileSync(beside, text);
  const run = await runGame(ws, exe, ['--write-movie', raw, '--disable-vsync', '--', `--film=${wish}`], { window: true, size: small, fps: RATE, home, timeout: 1_800_000 + film.to * 6000 + (film.to - film.from) * RATE * 6000 });
  rmSync(wish, { force: true });
  rmSync(beside, { force: true });
  const known = explain(run.text, ws);
  if (known) console.log(known);
  for (const error of run.errors) console.log(error);
  const stopped = run.text.match(/^FILM stopped: (.*)$/m);
  if (stopped) return { why: stopped[1].trim() };
  if (!run.text.includes('FILM done')) return { why: `the flight did not reach second ${film.to}\n${run.text.trim().split('\n').slice(-8).join('\n')}` };
  if (!existsSync(raw)) return { why: 'the movie writer wrote nothing' };
  const taken = openFilm(raw);
  const first = firstAfterSheet(taken);
  const count = Math.round((film.to - film.from) * RATE);
  let why = '';
  if (first < 0 || first + count > taken.pictures.length) why = `${taken.pictures.length} pictures were written, the first of the film is ${first}, ${count} are needed`;
  else if (sizeOf(taken.picture(first)).join() !== shown.join()) why = `the pictures are ${sizeOf(taken.picture(first)).join('x')}`;
  if (why) taken.close();
  return why ? { why } : { taken, first, count };
}

// The first picture, the action and the last one.
const stills = ({ from, action, to: end }) => [from, action, end - 0.05];

const run = (...more) => {
  const { status, stderr, error } = spawnSync(coder, ['-v', 'error', '-y', ...more], { encoding: 'utf8' });
  return status === 0 ? '' : `ffmpeg: ${(stderr || error?.message || '').trim()}`;
};

async function make(film) {
  if (!programs.has(film.over)) return `there is no folder ${film.over}`;
  const part = join(folder, `.part-${film.name}`);
  rmSync(part, { recursive: true, force: true });
  mkdirSync(part);
  const path = (end) => join(part, `${film.name}${end}`);
  const raw = join(part, 'raw.avi');
  const out = () => {
    rmSync(raw, { force: true });
    for (const file of readdirSync(part)) if (file.startsWith(film.name)) renameSync(join(part, file), join(folder, file));
  };
  try {
    if (level) {
      const peaks = {};
      const parts = [];
      for (const sound of ['mix', 'wind', 'effects']) {
        const { taken, first, count, why } = await take(film, film.sizes[0], sound, raw);
        if (why) return why;
        cutSound(taken, first, count, path('.wav'), GAIN);
        taken.close();
        const wav = readFileSync(path('.wav')).subarray(44);
        rmSync(path('.wav'));
        parts.push(Float64Array.from({ length: Math.floor(wav.length / 3) }, (_, i) => wav.readIntLE(i * 3, 3) / 2 ** 23));
      }
      peaks['with music'] = parts[0];
      peaks['in the film'] = parts[1].map((each, i) => each + parts[2][i]);
      for (const [called, all] of Object.entries(peaks)) console.log(`${film.name}: ${called} it peaks at ${(20 * Math.log10(all.reduce((most, each) => Math.max(most, Math.abs(each)), 1e-9))).toFixed(1)} dB`);
      return;
    }
    for (const size of film.sizes) {
      const called = `-${size.join('x')}`;
      const need = (film.to - film.from) * RATE * PICTURE * (size[0] * size[1] / 2073600) * 2 + 1e9;
      const { bavail, bsize } = statfsSync(folder);
      if (bavail * bsize < need) return `only ${(bavail * bsize / 1e9).toFixed(1)} GB are free in ${folder}, it needs ${(need / 1e9).toFixed(1)}`;
      const { taken, first, count, why } = await take(film, size, 'mix', raw);
      if (why) return why;
      if (look) {
        stills(film).forEach((second, i) => writeFileSync(path(`${called}-${i + 1}.jpg`), taken.picture(Math.min(first + count - 1, first + Math.round((second - film.from) * RATE) + 1))));
        taken.close();
        continue;
      }
      writeFileSync(path(`${called}.jpg`), taken.picture(first + Math.floor(count / 2)));
      const fault = cut(taken, first, count, RATE, path(`${called}.avi`));
      if (size === film.sizes[0]) cutSound(taken, first, count, path('-mix.wav'), GAIN);
      taken.close();
      if (fault) return fault;
    }
    if (look) return void out();
    for (const sound of SOUNDS.filter((each) => each !== 'mix')) {
      const { taken, first, count, why } = await take(film, film.sizes[0], sound, raw);
      if (why) return why;
      cutSound(taken, first, count, path(`-${sound}.wav`), GAIN);
      taken.close();
    }
    for (const size of coded ? film.sizes : []) {
      const called = `-${size.join('x')}`;
      // 50 Mb a second all the time. The sound in it is wind and effects, so that music can be put under it.
      const why = run('-i', path(`${called}.avi`), '-i', path('-wind.wav'), '-i', path('-effects.wav'), '-filter_complex',
        '[0:v]scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p[v];[1:a][2:a]amix=inputs=2:normalize=0[a]', '-map', '[v]', '-map', '[a]',
        '-c:v', 'libx264', '-threads', String(Math.max(1, availableParallelism() >> 1)), '-preset', 'medium', '-profile:v', 'high', '-b:v', '50M', '-minrate', '50M', '-maxrate', '50M', '-bufsize', '50M', '-x264-params', 'nal-hrd=cbr', '-r', String(RATE),
        '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', path(`${called}.mp4`));
      if (why) {
        rmSync(path(`${called}.mp4`), { force: true });
        out();
        return `${why} (the .avi is good)`;
      }
      rmSync(path(`${called}.avi`));
      rmSync(join(folder, `${film.name}${called}.avi`), { force: true });
    }
    out();
    if (coded) done[film.name] = JSON.stringify(film);
    writeFileSync(doneList, JSON.stringify(done));
  } finally {
    rmSync(part, { recursive: true, force: true });
  }
}

let failed = 0;
for (const film of films) {
  const begun = Date.now();
  const why = await make(film);
  if (why) failed++;
  console.log(`${why ? 'FAILED' : 'film'} ${film.name}${why ? `: ${why}` : ''}, after ${((Date.now() - begun) / 60000).toFixed(1)} min`);
}
letGo();
if (look || level) process.exit(failed ? 1 : 0);
// For whoever edits: what is there, where it is and when it happens.
const cell = (value) => `"${String(value).replaceAll('"', '""')}"`;
const rows = all.flatMap((film) => film.sizes.map((size) => ({ film, size, file: ['mp4', 'avi'].map((end) => `${film.name}-${size.join('x')}.${end}`).find((file) => existsSync(join(folder, file))) }))).filter(({ file }) => file)
  .map(({ film, size, file }) => [film.name, film.where, film.early ? 'yes' : 'no', (film.action - film.from).toFixed(1), (film.to - film.from).toFixed(1), size.join('x'), film.who, film.signs ? 'yes' : 'no', file, SOUNDS.map((sound) => `${film.name}-${sound}.wav`).join(' ')].map(cell).join(','));
writeFileSync(clips, `${['name', 'place', 'early development', 'second of the action', 'seconds', 'size', 'shows', 'signs', 'film', 'sounds'].map(cell).join(',')}\n${rows.join('\n')}\n`);
console.log(`${films.length - failed} of ${films.length} films in ${folder}, listed in clips.csv`);
process.exit(failed ? 1 : 0);
