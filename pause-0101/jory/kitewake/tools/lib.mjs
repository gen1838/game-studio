// Shared by setup, build, test and shot. Node 22, no packages, Windows and Linux.
// Every build is made from a copy, so a build is one moment of the sources and Godot never writes into
// the project. Programs, caches and saves of test runs stay in .tools/.
//   Without --own: a copy of the working tree in .tools/, one user at a time.
//   With --own a,b: the last commit plus these folders from the working tree, in .tools/own/<a+b>/.
import { spawn, spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { chmodSync, copyFileSync, existsSync, linkSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, statSync, statfsSync, utimesSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { setTimeout as sleep } from 'node:timers/promises';
import { fileURLToPath } from 'node:url';

export const project = resolve(dirname(fileURLToPath(import.meta.url)), '..');
export const tools = join(project, '.tools');
export const windows = process.platform === 'win32';
export const host = windows ? 'Windows' : 'Linux';
export const program = (name) => (windows ? `${name}.exe` : `${name}.x86_64`);

const DRIVER = 'Driver="*res://core/driver/test_driver.gd"';
const onlyForTests = (path) => path.startsWith('core/driver/') || path.startsWith('tests/');
// These belong to the tools and must fit them, so they always come from the working tree.
const partOfTools = (path) => path.startsWith('core/driver/') || path === 'tests/run.gd' || path === 'tests/check.gd';
const isText = (path) => /\.(gd|tscn|tres|json|cfg|godot|gdshader|gdshaderinc|svg|import|txt)$/.test(path);
const OWNERS = {
  core: 'architect', tools: 'architect', 'project.godot': 'architect', 'export_presets.cfg': 'architect', rules: 'designer', flight: 'gameplay',
  sky: 'environment', props: 'props', look: 'art', 'look/effects': 'effects', 'look/effects.tscn': 'effects',
  pilots: 'npc', flights: 'levels', story: 'narrative', faces: 'characters', ui: 'ux', sound: 'audio',
};
// The entry above that a file falls under. The longest wins: look/effects/bolts.gd is not art's.
const entryOf = (path) => Object.keys(OWNERS).filter((key) => path === key || path.startsWith(`${key}/`)).sort((a, b) => b.length - a.length)[0];

export function fail(message) {
  console.error(message);
  process.exit(1);
}
// Takes "--name value" out of a list of arguments.
export const option = (args, name) => (args.includes(name) ? args.splice(args.indexOf(name), 2)[1] ?? fail(`${name} needs a value`) : undefined);

// Godot and its templates, as setup.mjs wrote them down.
export function engine() {
  const file = join(tools, 'godot.json');
  const found = existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : {};
  if (process.env.KITEWAKE_GODOT) found.editor = process.env.KITEWAKE_GODOT;
  const templates = found.templates;
  if (!found.editor || !existsSync(found.editor) || !templates || !existsSync(templates)) return null;
  return {
    editor: found.editor,
    template: (platform, kind) => join(templates, platform === 'Windows' ? `windows_${kind}_x86_64.exe` : `linux_${kind}.x86_64`),
  };
}

export async function needEngine() {
  if (!engine()) await (await import('./setup.mjs')).setup();
  return engine() ?? fail('No Godot. Run: node kitewake/tools/setup.mjs');
}

// ---- Where one caller works, and which files it sees

// wish: the value of --own, such as "kitewake/sound,kitewake/tests/test_core.gd", or nothing.
export function workspace(wish) {
  if (!wish) return { base: tools, own: null };
  const own = [...new Set(wish.split(',').filter(Boolean).map((name) => {
    const path = [resolve(project, '..', name), resolve(project, name)].map((full) => relative(project, full).replaceAll('\\', '/'))
      // A role's folder may be named before its first file is there.
      .find((inside) => inside && !inside.startsWith('..') && (existsSync(join(project, inside)) || Object.hasOwn(OWNERS, inside)));
    return path ?? fail(`--own: there is no ${name} in ${project}`);
  }))].sort();
  const base = join(tools, 'own', own.join('+').replaceAll('/', '-'));
  mkdirSync(base, { recursive: true });
  return { base, own };
}
// A folder brings its checks along: "sound" also means tests/test_sound_*.gd, tests/sound_*.gd and tests/drives/sound_*.
// It brings the scene of its name, look/effects.tscn, but not a folder inside it that another role owns.
const isOwn = (ws, path) => partOfTools(path) || ws.own.some((own) => path === own || path === `${own}.tscn`
  || (path.startsWith(`${own}/`) && (entryOf(path) ?? '').length <= own.length)
  || ((!own.includes('/') || Object.hasOwn(OWNERS, own)) && new RegExp(`^tests/(drives/)?(test_)?${own.split('/').at(-1)}[_.]`).test(path)));

// Paths use "/" and start inside kitewake/. As in Godot itself, a folder with a .gdignore file is left
// out: use one for scripts that make sounds or pictures.
const belongs = (path) => !/(^|\/)\./.test(path) && !/^(tools|builds)(\/|$)/.test(path) && !/\.(md|uid|pck|exe|x86_64|tmp)$/.test(path);
function inTree(folder = '') {
  if (existsSync(join(project, folder, '.gdignore'))) return [];
  return readdirSync(join(project, folder), { withFileTypes: true }).flatMap((entry) => {
    const path = folder ? `${folder}/${entry.name}` : entry.name;
    return !belongs(path) ? [] : entry.isDirectory() ? inTree(path) : [path];
  });
}
function inCommit() {
  const git = (args, input) => {
    const run = spawnSync('git', args, { cwd: project, input, maxBuffer: 1 << 30 });
    return run.status === 0 ? run.stdout : fail(`--own needs git: git ${args.join(' ')}\n${run.stderr ?? run.error?.message}`);
  };
  const all = git(['ls-tree', '-r', '-z', 'HEAD']).toString().split('\0').filter(Boolean).map((line) => {
    const [about, path] = line.split('\t');
    return { path, blob: about.split(' ')[2] };
  });
  const closed = all.filter(({ path }) => path.endsWith('/.gdignore')).map(({ path }) => path.slice(0, -'.gdignore'.length));
  const wanted = all.filter(({ path }) => belongs(path) && !closed.some((folder) => path.startsWith(folder)));
  const bytes = git(['cat-file', '--batch'], `${wanted.map(({ blob }) => blob).join('\n')}\n`);
  let at = 0;
  return wanted.map(({ path }) => {
    const start = bytes.indexOf(10, at) + 1;
    const size = Number(bytes.subarray(at, start).toString().trim().split(' ')[2]);
    at = start + size + 1;
    return [path, bytes.subarray(start, start + size)];
  });
}
// Every file this caller builds from, as path => bytes. Read once, so that it is one moment.
export function gather(ws) {
  const files = new Map(ws.own ? inCommit().filter(([path]) => !isOwn(ws, path)) : []);
  for (const path of inTree()) {
    if (ws.own && !isOwn(ws, path)) continue;
    // Somebody may delete a file while we read.
    try { files.set(path, readFileSync(join(project, path))); } catch (error) { if (error.code !== 'ENOENT') throw error; }
  }
  return new Map([...files].sort(([a], [b]) => (a < b ? -1 : 1)).map(([path, bytes]) => [path, sameEnds(path, bytes)]));
}
// Git on Windows may change line ends. The build ID must not change with them, nor the names under
// which the engine stores its shaders, which it makes from their text.
export const sameEnds = (path, bytes) => (isText(path) ? Buffer.from(bytes.toString('utf8').replaceAll('\r\n', '\n')) : bytes);

// ---- Taking turns, and running programs

const held = new Set();
const running = new Set();
process.on('exit', () => {
  for (const child of running) stop(child);
  for (const lock of held) letGo(lock);
});
for (const signal of ['SIGINT', 'SIGTERM', 'SIGHUP']) process.on(signal, () => process.exit(1));

// Without --own the whole run has the working tree's copy to itself, as before. With --own only two runs
// with the very same folders take turns, and only while they pack. Returns a function that lets go.
export async function takeTurn(ws, kind = 'test') {
  mkdirSync(ws.base, { recursive: true });
  const lock = join(ws.base, ws.own ? `lock-${kind}` : 'lock');
  if (held.has(lock)) return () => {};
  let told = false;
  for (const start = Date.now(); ; await sleep(250)) {
    try {
      writeFileSync(lock, String(process.pid), { flag: 'wx' });
      break;
    } catch (error) {
      if (error.code !== 'EEXIST' && error.code !== 'EPERM') throw error;
    }
    const owner = Number(readIf(lock));
    if (owner && !alive(owner)) rmSync(lock, { force: true });
    else if (Date.now() - start > 600_000) fail(`Still waiting for process ${owner || '?'}. If it is not a Kitewake tool, delete ${lock}`);
    else if (!told) {
      told = true;
      console.error(`Waiting for another Kitewake tool (process ${owner || '?'}).${ws.own ? '' : ' With --own <your folders> you would not have to.'}`);
    }
  }
  held.add(lock);
  return () => letGo(lock);
}
function letGo(lock) {
  if (held.delete(lock) && readIf(lock) === String(process.pid)) rmSync(lock, { force: true });
}
function readIf(path) {
  try { return readFileSync(path, 'utf8'); } catch { return ''; }
}
function alive(pid) {
  try { process.kill(pid, 0); return true; } catch (error) { return error.code === 'EPERM'; }
}

// Starts a program and gives { code, text } when it has ended. After `timeout` ms it is stopped.
function launch(command, args, { env, cwd, timeout }) {
  return new Promise((done) => {
    // A group of its own on Linux, so that stopping xvfb-run also stops the game inside it.
    const child = spawn(command, args, { env, cwd, stdio: ['ignore', 'pipe', 'pipe'], detached: !windows, windowsHide: true });
    const parts = [];
    let note = '';
    running.add(child);
    const timer = setTimeout(() => { note = `\nStopped after ${timeout / 1000} s.`; stop(child); }, timeout);
    const end = (code) => {
      clearTimeout(timer);
      running.delete(child);
      done({ code: note ? 1 : code ?? 1, text: Buffer.concat(parts).toString() + note });
    };
    child.stdout.on('data', (part) => parts.push(part));
    child.stderr.on('data', (part) => parts.push(part));
    child.on('error', (error) => { note = `\n${error.message}`; end(1); });
    child.on('close', end);
  });
}
function stop(child) {
  try { if (windows) child.kill(); else process.kill(-child.pid, 'SIGKILL'); } catch { /* It has ended by itself. */ }
}
// At most `most` of the works handed to the returned function run at the same time, in the order given.
export function limit(most) {
  const waiting = [];
  let busy = 0;
  const next = () => {
    if (busy >= most || !waiting.length) return;
    busy++;
    const { work, done, failed } = waiting.shift();
    work().then(done, failed).finally(() => { busy--; next(); });
  };
  return (work) => new Promise((done, failed) => { waiting.push({ work, done, failed }); next(); });
}
// Settings, caches and saves of our own runs live in .tools/, never in the player's folders.
export function homeless(home = join(tools, 'home')) {
  mkdirSync(home, { recursive: true });
  return { ...process.env, XDG_DATA_HOME: home, XDG_CONFIG_HOME: home, XDG_CACHE_HOME: home, APPDATA: home, LOCALAPPDATA: home };
}

// ---- Room on the disk

const UNUSED = 2 * 3600_000; // ms after its last use until a packed program goes
const ROOM = 1.5 * 1024 ** 3;
const used = new Set();
process.on('exit', () => { for (const mark of used) rmSync(mark, { force: true }); });
// Says in the folder of a packed program that this process needs it.
export function use(folder) {
  mkdirSync(folder, { recursive: true });
  const mark = join(folder, `used-by-${process.pid}`);
  writeFileSync(mark, '');
  used.add(mark);
}
const inUse = (folder) => readdirSync(folder).some((name) => name.startsWith('used-by-') && alive(Number(name.slice('used-by-'.length))));
// Removes the packed programs in these folders that nobody has used for two hours and no run needs now.
export function sweep(folders, now = Date.now()) {
  for (const runs of folders.filter(existsSync)) for (const name of readdirSync(runs)) {
    const path = join(runs, name);
    // Another tool may be removing it, too, and Windows keeps the files of a running program.
    try { if (now - statSync(path).mtimeMs > UNUSED && !inUse(path)) rmSync(path, { recursive: true, force: true }); } catch { /* next time */ }
  }
}
export const tooFull = (free) => (free < ROOM
  ? `Stopped, nothing was run: only ${(free / 1024 ** 3).toFixed(1)} GB are free on the disk of ${tools}, and Kitewake's tools need 1.5 GB. Make room, then start again.` : '');
function makeRoom() {
  const own = join(tools, 'own');
  sweep([tools, ...(existsSync(own) ? readdirSync(own).map((name) => join(own, name)) : [])].map((base) => join(base, 'run')));
  const { bavail, bsize } = statfsSync(tools);
  const problem = tooFull(bavail * bsize);
  if (problem) fail(problem);
}

// ---- Building

const hash = (...parts) => parts.reduce((h, part) => h.update(part).update('\0'), createHash('sha256')).digest('hex');

// Writes the files to <base>/stage/<kind>. kind: "test" (with driver and checks) or "release".
// The build ID covers the game's own files only, so a test build and a release of one game share it.
export function stage(ws, kind, sources = gather(ws)) {
  makeRoom();
  const { template } = engine();
  const folder = join(ws.base, 'stage', kind);
  const files = new Map([...sources].filter(([path]) => kind === 'test' || !onlyForTests(path)));
  const id = `kite-${hash(...[...files].filter(([path]) => !onlyForTests(path)).flat()).slice(0, 12)}`;
  files.set('core/build.json', Buffer.from(JSON.stringify({ id, kind })));
  if (kind === 'test') {
    const settings = files.get('project.godot').toString().replace('[autoload]\n', `[autoload]\n\n${DRIVER}`);
    if (!settings.includes(DRIVER)) fail('project.godot has no [autoload] line for the test driver');
    files.set('project.godot', Buffer.from(settings));
  }
  let platform = '';
  files.set('export_presets.cfg', Buffer.from(files.get('export_presets.cfg').toString().split('\n').map((line) => {
    platform = line.match(/^platform="(\w+)/)?.[1] ?? platform;
    const kindOf = line.match(/^custom_template\/(debug|release)=/)?.[1];
    return kindOf ? `custom_template/${kindOf}="${template(platform, kindOf).replaceAll('\\', '/')}"` : line;
  }).join('\n')));

  // Only what changed is written, so Godot imports only that. Its .import file goes too, or Godot may keep
  // what it made of the file before. Settings that belong to the sources are written again.
  const listFile = join(folder, '.godot', 'kitewake-stage.json');
  const before = JSON.parse(readIf(listFile) || '{}');
  const now = {};
  for (const [path, bytes] of files) {
    now[path] = hash(bytes);
    const target = join(folder, path);
    if (before[path] === now[path] && existsSync(target)) continue;
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, bytes);
    const settings = files.get(`${path}.import`);
    if (settings) writeFileSync(`${target}.import`, settings);
    else rmSync(`${target}.import`, { force: true });
  }
  for (const path of Object.keys(before)) {
    if (!now[path]) for (const end of ['', '.uid', '.import']) rmSync(join(folder, path + end), { force: true });
  }
  mkdirSync(dirname(listFile), { recursive: true });
  writeFileSync(listFile, JSON.stringify(now));
  return { ws, folder, id, kind, all: hash(JSON.stringify(now)).slice(0, 12), files: [...files.keys()] };
}

// Exports a stage and returns the errors Godot reported. mode: "pack" gives only the .pck, "release"
// or "debug" a finished program.
export async function exportStage(staged, platform, mode, target) {
  const godot = (args) => launch(engine().editor, ['--headless', '--path', staged.folder, ...args], { env: homeless(join(staged.ws.base, 'home')), timeout: 600_000 });
  const preset = staged.kind === 'test' ? `${platform} test` : platform;
  mkdirSync(dirname(target), { recursive: true });
  rmSync(target, { force: true });
  // Godot reuses converted scenes, even one made while a file it needs was missing. Convert afresh.
  rmSync(join(staged.folder, '.godot', 'exported'), { recursive: true, force: true });
  // The first look at a project only registers its class names. Without it the export sees errors.
  const known = join(staged.folder, '.godot', 'global_script_class_cache.cfg');
  if (!existsSync(known)) await godot(['--import']);
  // Godot marks a file that did not import and then leaves it out without a word. Without the mark the
  // export tries again, and says so if it fails again.
  for (const path of staged.files) {
    const mark = join(staged.folder, `${path}.import`);
    if (/^valid=false/m.test(readIf(mark))) rmSync(mark, { force: true });
  }
  const run = await godot([`--export-${mode}`, preset, target]);
  const errors = errorsIn(run.text);
  const made = run.code === 0 && existsSync(target);
  if (!made || errors.length) {
    const log = join(staged.ws.base, `last-export-${staged.kind}.log`);
    writeFileSync(log, run.text);
    const why = explain(run.text, staged.ws) || errors.join('\n');
    if (!made) fail(`Export failed. Log: ${log}\n${why}`);
    console.error(`Exported with errors. Log: ${log}\n${why}`);
  }
  return errors;
}

// A program with its .pck beside it, for this computer. Reused while the sources do not change.
export async function testProgram(ws, sources) {
  const staged = stage(ws, 'test', sources);
  const runs = join(ws.base, 'run');
  const folder = join(runs, staged.all);
  const pack = join(folder, 'Kitewake.pck');
  const faulty = join(folder, 'had-errors');
  use(folder);
  if (!existsSync(pack) || existsSync(faulty)) {
    const fresh = join(folder, 'new.pck');
    rmSync(faulty, { force: true });
    if ((await exportStage(staged, host, 'pack', fresh)).length) writeFileSync(faulty, '');
    place(engine().template(host, 'debug'), join(folder, program('Kitewake')));
    renameSync(fresh, pack);
  }
  utimesSync(folder, new Date(), new Date());
  const old = readdirSync(runs).map((name) => join(runs, name)).sort((a, b) => statSync(b).mtimeMs - statSync(a).mtimeMs).slice(4);
  // Windows keeps the files of a program that still runs. They go next time.
  for (const path of old) try { if (!inUse(path)) rmSync(path, { recursive: true, force: true }); } catch { /* next time */ }
  return { ...staged, folder, stage: staged.folder, pack, exe: join(folder, program('Kitewake')) };
}
// A link instead of a copy where the disk allows it: the program is 77 MB.
export function place(from, to) {
  rmSync(to, { force: true });
  try { linkSync(from, to); } catch { copyFileSync(from, to); if (!windows) chmodSync(to, 0o755); }
}

// Starts a finished program. window: draw it (under xvfb where there is no screen). fps 0: in real time.
export async function runGame(ws, exe, args, { window = false, size = '1280x720', timeout = 300_000, home = join(ws.base, 'home'), fps = 60, sound = false } = {}) {
  const [width, height] = size.split('x');
  const own = [...(fps ? ['--fixed-fps', String(fps)] : []), ...(sound ? [] : ['--audio-driver', 'Dummy']), ...(window ? ['--resolution', size] : ['--headless']), ...args];
  const hidden = window && !windows && !process.env.DISPLAY;
  // Everybody starts looking for a free screen at another number, because several may start at once.
  const [command, all] = hidden
    ? ['xvfb-run', ['-n', String(100 + (process.pid % 800)), '-a', '-s', `-screen 0 ${width}x${height}x24`, exe, ...own]]
    : [exe, own];
  const { code, text } = await launch(command, all, { env: homeless(home), timeout, cwd: dirname(exe) });
  return { code, text, errors: errorsIn(text) };
}

// ---- Saying what went wrong

const plainLines = (text) => text.split(/\r?\n/).map((line) => line.replace(/\x1b\[[0-9;]*m/g, '').trim());
const isError = (line) => /^(SCRIPT ERROR|SHADER ERROR|ERROR|USER ERROR|USER SCRIPT ERROR):/.test(line);
// Warnings that mean something is drawn wrong or is not there. The first is only said by a run with a window.
const isFault = (line) => /^(USER )?WARNING: .*(uses global parameter (texture )?'\w+', but it was removed|\bpart \S+ is missing)/.test(line);
export const errorsIn = (text) => [...new Set(plainLines(text).filter((line) => isError(line) || isFault(line)))];

const BROKEN = /Parse Error|Parse error|Compile Error|Failed to load|Failed loading|Failed to instantiate|Error importing|Cannot open file|Attempt to open script|Could not (load|preload|resolve|find|parse)|Preload file/;
// Whose folder a file is in: ["ui/", "ux"]. A check belongs to the folder it is named after.
export function ownerOf(path) {
  const top = path.split('/')[0];
  const topic = path.match(/^tests\/(?:drives\/)?(?:test_)?([a-z]+)/)?.[1];
  if (top === 'tests') return ['tests/', OWNERS[Object.keys(OWNERS).find((key) => key.split('/').at(-1) === topic)] ?? 'architect'];
  const entry = entryOf(path) ?? top;
  return [entry === path ? path : `${entry}/`, OWNERS[entry] ?? 'nobody yet'];
}
// Turns Godot's output into one line for each file that does not import, load or parse. Empty if none.
export function explain(text, ws) {
  const lines = plainLines(text);
  const found = new Map();
  lines.forEach((line, i) => {
    if (!isError(line) || !BROKEN.test(line)) return;
    const message = line.replace(/^[A-Z ]+: /, '');
    const after = lines.slice(i + 1, i + 4).findIndex(isError);
    const where = lines.slice(i + 1, after < 0 ? i + 4 : i + 1 + after).join(' ').match(/res:\/\/([^\s'")]+?\.\w+):(\d+)/);
    const named = message.match(/res:\/\/([^\s'")]+)/);
    // A parse error is where it stands. Anything else is about the file it names.
    const [path, number] = /Parse Error|Compile Error/.test(message) && where ? [where[1], where[2]] : named ? [named[1].replace(/[.:,]+$/, '')] : [];
    if (!path) return;
    const best = found.get(path);
    if (!best || (number && !best.number)) found.set(path, { number, message });
  });
  if (!found.size) return '';
  let others = false;
  const told = [...found].slice(0, 12).map(([path, { number, message }]) => {
    const [folder, owner] = ownerOf(path);
    const mine = ws.own && isOwn(ws, path);
    const missing = !existsSync(join(project, path)) ? ' The file does not exist.' : ws.own && !mine && !inCommitted(path) ? ' It is not committed yet, so your private copy lacks it.' : '';
    others ||= !mine;
    return `BROKEN ${path}${number ? `:${number}` : ''}, folder ${folder}, owner ${owner}${mine ? ' (in your --own)' : ''}: ${message}${missing}`;
  });
  if (found.size > told.length) told.push(`and ${found.size - told.length} more files`);
  if (others) {
    told.push(ws.own ? 'Files outside your --own come from the last commit. If you need newer ones, add their folder to --own.'
      : 'Somebody may be saving right now. With --own <your folders> you see only your own changes and the last commit.');
  }
  return told.join('\n');
}
let committed;
function inCommitted(path) {
  committed ??= new Set(spawnSync('git', ['ls-tree', '-r', '-z', '--name-only', 'HEAD'], { cwd: project, encoding: 'utf8', maxBuffer: 1 << 28 }).stdout?.split('\0'));
  return committed.has(path);
}
