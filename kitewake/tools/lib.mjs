// Shared by setup, build, test and shot. Node 22, no packages, Windows and Linux.
// Every build is made from a copy in .tools/stage/, so a build is one moment of the sources and
// Godot never writes into the project. Programs, caches and saves of test runs stay in .tools/.
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { chmodSync, copyFileSync, existsSync, linkSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, statSync, utimesSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

export const project = resolve(dirname(fileURLToPath(import.meta.url)), '..');
export const tools = join(project, '.tools');
export const windows = process.platform === 'win32';
export const host = windows ? 'Windows' : 'Linux';
export const program = (name) => (windows ? `${name}.exe` : `${name}.x86_64`);

const DRIVER = 'Driver="*res://core/driver/test_driver.gd"';
const onlyForTests = (path) => path.startsWith('core/driver/') || path.startsWith('tests/');
const isText = (path) => /\.(gd|tscn|tres|json|cfg|godot|gdshader|gdshaderinc|svg|import|txt)$/.test(path);
const sleep = (ms) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);

export function fail(message) {
  console.error(message);
  process.exit(1);
}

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

// One heavy process at a time, over all agents. Waits up to ten minutes.
export function withLock(work) {
  mkdirSync(tools, { recursive: true });
  const lock = join(tools, 'lock');
  let told = false;
  for (const start = Date.now(); ; sleep(250)) {
    try {
      writeFileSync(lock, String(process.pid), { flag: 'wx' });
      break;
    } catch (error) {
      if (error.code !== 'EEXIST' && error.code !== 'EPERM') throw error;
    }
    const owner = Number(readIf(lock));
    if (owner && !alive(owner)) rmSync(lock, { force: true });
    else if (Date.now() - start > 600_000) fail(`Still waiting for process ${owner || '?'}. If it is not a Kitewake tool, delete ${lock}`);
    else if (!told) told = console.error(`Waiting for another Kitewake tool (process ${owner || '?'}).`) ?? true;
  }
  const release = () => { if (readIf(lock) === String(process.pid)) rmSync(lock, { force: true }); };
  process.once('exit', release);
  try {
    return work();
  } finally {
    release();
    process.removeListener('exit', release);
  }
}
function readIf(path) {
  try { return readFileSync(path, 'utf8'); } catch { return ''; }
}
function alive(pid) {
  try { process.kill(pid, 0); return true; } catch (error) { return error.code === 'EPERM'; }
}

// Paths with "/" of every file that belongs to the game or its checks. As in Godot itself, a folder
// with a .gdignore file is left out: use one for scripts that make sounds or pictures.
function sources(folder = '') {
  if (existsSync(join(project, folder, '.gdignore'))) return [];
  return readdirSync(join(project, folder), { withFileTypes: true }).flatMap((entry) => {
    const path = folder ? `${folder}/${entry.name}` : entry.name;
    if (entry.name.startsWith('.') || ['tools', 'builds'].includes(path) || /\.(md|uid|pck|exe|x86_64|tmp)$/.test(entry.name)) return [];
    return entry.isDirectory() ? sources(path) : [path];
  }).sort();
}
function read(path) {
  const bytes = readFileSync(join(project, path));
  // Git on Windows may change line ends. The build ID must not change with them.
  return isText(path) ? Buffer.from(bytes.toString('utf8').replaceAll('\r\n', '\n')) : bytes;
}
const hash = (...parts) => parts.reduce((h, part) => h.update(part).update('\0'), createHash('sha256')).digest('hex');

// Copies the sources to .tools/stage/<kind>. kind: "test" (with driver and checks) or "release".
// The build ID covers the game's own files only, so a test build and a release of one game share it.
export function stage(kind) {
  const { template } = engine();
  const folder = join(tools, 'stage', kind);
  const files = new Map();
  for (const path of sources()) if (kind === 'test' || !onlyForTests(path)) files.set(path, read(path));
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

  // Only what changed is written, so Godot imports only that. Its own .uid and .import files stay.
  const listFile = join(folder, '.godot', 'kitewake-stage.json');
  const before = JSON.parse(readIf(listFile) || '{}');
  const now = {};
  for (const [path, bytes] of files) {
    now[path] = hash(bytes);
    const target = join(folder, path);
    if (before[path] === now[path] && existsSync(target)) continue;
    mkdirSync(dirname(target), { recursive: true });
    writeFileSync(target, bytes);
  }
  for (const path of Object.keys(before)) {
    if (!now[path]) for (const end of ['', '.uid', '.import']) rmSync(join(folder, path + end), { force: true });
  }
  mkdirSync(dirname(listFile), { recursive: true });
  writeFileSync(listFile, JSON.stringify(now));
  return { folder, id, kind, all: hash(JSON.stringify(now)).slice(0, 12), files: [...files.keys()] };
}

// Runs Godot without a window. Returns its output; a script error in it is a failure.
function godot(folder, args) {
  const run = spawnSync(engine().editor, ['--headless', '--path', folder, ...args], { encoding: 'utf8', env: homeless(), timeout: 600_000, maxBuffer: 1 << 28 });
  const text = `${run.stdout ?? ''}${run.stderr ?? ''}${run.error ? `\n${run.error.message}` : ''}`;
  return { ok: run.status === 0, text };
}
// Settings, caches and saves of our own runs live in .tools/home, never in the player's folders.
export function homeless() {
  const home = join(tools, 'home');
  mkdirSync(home, { recursive: true });
  return { ...process.env, XDG_DATA_HOME: home, XDG_CONFIG_HOME: home, XDG_CACHE_HOME: home, APPDATA: home, LOCALAPPDATA: home };
}
export const errorsIn = (text) => text.split(/\r?\n/).map((line) => line.replace(/\x1b\[[0-9;]*m/g, '').trim())
  .filter((line, i, all) => /^(SCRIPT ERROR|SHADER ERROR|ERROR|USER ERROR|USER SCRIPT ERROR):/.test(line) && all.indexOf(line) === i);

// Exports a stage and returns the errors Godot reported. mode: "pack" gives only the .pck, "release"
// or "debug" a finished program.
export function exportStage(staged, platform, mode, target) {
  const preset = staged.kind === 'test' ? `${platform} test` : platform;
  mkdirSync(dirname(target), { recursive: true });
  rmSync(target, { force: true });
  // Godot reuses converted scenes, even one made while a file it needs was missing. Convert afresh.
  rmSync(join(staged.folder, '.godot', 'exported'), { recursive: true, force: true });
  // The first look at a project only registers its class names. Without it the export sees errors.
  const known = join(staged.folder, '.godot', 'global_script_class_cache.cfg');
  if (!existsSync(known)) godot(staged.folder, ['--import']);
  const run = godot(staged.folder, [`--export-${mode}`, preset, target]);
  const errors = errorsIn(run.text);
  if (!run.ok || !existsSync(target) || errors.length) {
    writeFileSync(join(tools, 'last-export.log'), run.text);
    if (!run.ok || !existsSync(target)) fail(`Export failed. Log: ${join(tools, 'last-export.log')}\n${errors.join('\n')}`);
    console.error(`Exported with errors, so a part is broken or half saved:\n${errors.join('\n')}`);
  }
  return errors;
}

// A program with its .pck beside it, for this computer. Reused while the sources do not change.
export function testProgram() {
  const staged = stage('test');
  const runs = join(tools, 'run');
  const folder = join(runs, staged.all);
  const pack = join(folder, 'Kitewake.pck');
  const faulty = join(folder, 'had-errors');
  if (!existsSync(pack) || existsSync(faulty)) {
    const fresh = join(folder, 'new.pck');
    rmSync(faulty, { force: true });
    if (exportStage(staged, host, 'pack', fresh).length) writeFileSync(faulty, '');
    place(engine().template(host, 'debug'), join(folder, program('Kitewake')));
    renameSync(fresh, pack);
  }
  utimesSync(folder, new Date(), new Date());
  const old = readdirSync(runs).map((name) => join(runs, name)).sort((a, b) => statSync(b).mtimeMs - statSync(a).mtimeMs).slice(4);
  for (const path of old) rmSync(path, { recursive: true, force: true });
  return { ...staged, folder, stage: staged.folder, pack, exe: join(folder, program('Kitewake')) };
}
// A link instead of a copy where the disk allows it: the program is 77 MB.
export function place(from, to) {
  rmSync(to, { force: true });
  try { linkSync(from, to); } catch { copyFileSync(from, to); if (!windows) chmodSync(to, 0o755); }
}

// Starts a finished program. window: draw it (under xvfb where there is no screen).
export function runGame(exe, args, { window = false, size = '1280x720', timeout = 300_000 } = {}) {
  const [width, height] = size.split('x');
  const own = ['--fixed-fps', '60', '--audio-driver', 'Dummy', ...(window ? ['--resolution', size] : ['--headless']), ...args];
  const hidden = window && !windows && !process.env.DISPLAY;
  // "timeout" stops the game itself; stopping only xvfb-run would leave it running.
  const [command, all] = hidden
    ? ['xvfb-run', ['-a', '-s', `-screen 0 ${width}x${height}x24`, 'timeout', String(Math.ceil(timeout / 1000)), exe, ...own]]
    : [exe, own];
  const run = spawnSync(command, all, { encoding: 'utf8', env: homeless(), timeout: hidden ? timeout + 10_000 : timeout, maxBuffer: 1 << 28, cwd: dirname(exe) });
  const text = `${run.stdout ?? ''}${run.stderr ?? ''}${run.error ? `\n${run.error.message}` : ''}`;
  return { code: run.status ?? 1, text, errors: errorsIn(text) };
}
export const shown = (path) => relative(process.cwd(), path) || '.';
