// node kitewake/tools/setup.mjs [--again]
// Finds or gets Godot 4.8 and its export templates, and writes down where they are in .tools/godot.json.
// Nothing is installed on the system. With Nix it takes the fixed package below, otherwise (Windows)
// the official release, checked against its published SHA-512. The download is about 1.3 GB, once.
// NOT TESTED: the download branch has never run on Windows.
import { spawnSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { chmodSync, createWriteStream, existsSync, mkdirSync, readFileSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { Readable, Transform } from 'node:stream';
import { pipeline } from 'node:stream/promises';
import { pathToFileURL } from 'node:url';
import { engine, fail, homeless, tools, windows } from './lib.mjs';

const NIX_SOURCE = 'https://releases.nixos.org/nixos/unstable/nixos-27.05pre1143916.23bf3288d87f/nixexprs.tar.xz';
const NIX_GODOT = '/nix/store/4cwc9kf3vx55avsj3q7c35nkd90r795c-godot-4.8-stable';
const NIX_TEMPLATES = '/nix/store/a5k1l0k4pxwbk2sgyb9l6i8kq65a193c-godot-export-templates-bin-4.8-stable';
const NIX_BUILD = ['nix-build', '/nix/var/nix/profiles/default/bin/nix-build'];
const RELEASE = 'https://github.com/godotengine/godot/releases/download/4.8-stable/';
const TEMPLATE_FILES = ['windows_debug_x86_64.exe', 'windows_release_x86_64.exe', 'linux_debug.x86_64', 'linux_release.x86_64'];

export async function setup(again = false) {
  mkdirSync(tools, { recursive: true });
  writeFileSync(join(tools, '.gdignore'), '');
  if (!again && engine()) return engine();
  const found = fromNix(again) ?? await fromRelease();
  writeFileSync(join(tools, 'godot.json'), JSON.stringify(found, null, 2));
  const check = spawnSync(found.editor, ['--version'], { encoding: 'utf8', env: homeless(), timeout: 60_000 });
  if (check.status !== 0 || !check.stdout.startsWith('4.8.')) fail(`This Godot does not start or is not 4.8: ${found.editor}\n${check.stdout}${check.stderr}`);
  const missing = TEMPLATE_FILES.filter((name) => !existsSync(join(found.templates, name)));
  if (missing.length) fail(`Missing in ${found.templates}: ${missing.join(', ')}`);
  return engine();
}

function fromNix(again) {
  if (windows) return null;
  let [godot, templates] = [NIX_GODOT, NIX_TEMPLATES];
  if (again || !existsSync(godot) || !existsSync(templates)) {
    const nix = NIX_BUILD.find((command) => spawnSync(command, ['--version']).status === 0);
    if (!nix) return null;
    const get = (attribute) => {
      console.error(`Getting ${attribute} from Nix.`);
      const run = spawnSync(nix, [NIX_SOURCE, '-A', attribute, '--max-jobs', '0', '--out-link', join(tools, attribute)], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] });
      return run.status === 0 ? run.stdout.trim().split('\n').at(-1) : fail(`Nix could not get ${attribute}`);
    };
    [godot, templates] = [get('godot_4_8'), get('godot_4_8-export-templates-bin')];
  }
  return { editor: join(godot, 'bin', 'godot'), templates: join(templates, 'share/godot/export_templates/4.8.stable') };
}

async function fromRelease() {
  const base = join(tools, 'godot');
  const name = windows ? 'Godot_v4.8-stable_win64.exe' : 'Godot_v4.8-stable_linux.x86_64';
  // On Windows the console program is used, because it passes its output on.
  const editor = join(base, windows ? 'Godot_v4.8-stable_win64_console.exe' : name);
  const templates = join(base, 'templates');
  mkdirSync(base, { recursive: true });
  const sums = await (await get('SHA512-SUMS.txt')).text();
  if (!existsSync(editor)) unpack(await download(`${name}.zip`, base, sums), base, []);
  if (TEMPLATE_FILES.some((file) => !existsSync(join(templates, file)))) {
    const archive = await download('Godot_v4.8-stable_export_templates.tpz', base, sums);
    unpack(archive, base, TEMPLATE_FILES.map((file) => `templates/${file}`));
  }
  if (!windows) for (const file of [editor, ...TEMPLATE_FILES.slice(2).map((f) => join(templates, f))]) chmodSync(file, 0o755);
  return { editor, templates };
}

async function get(name) {
  const answer = await fetch(RELEASE + name);
  if (!answer.ok) fail(`${RELEASE}${name} answered ${answer.status}`);
  return answer;
}

async function download(name, folder, sums) {
  const wanted = sums.split('\n').map((line) => line.trim().split(/\s+\*?/)).find(([, file]) => file === name)?.[0];
  if (!wanted) fail(`SHA512-SUMS.txt does not list ${name}`);
  console.error(`Downloading ${name}.`);
  const target = join(folder, name);
  const hash = createHash('sha512');
  const count = new Transform({ transform(chunk, _encoding, done) { hash.update(chunk); done(null, chunk); } });
  await pipeline(Readable.fromWeb((await get(name)).body), count, createWriteStream(`${target}.part`));
  if (hash.digest('hex') !== wanted) {
    rmSync(`${target}.part`);
    fail(`${name} does not match its published SHA-512. Nothing was unpacked.`);
  }
  renameSync(`${target}.part`, target);
  return target;
}

// Windows 10 and later come with a tar that reads zip files. Git's own tar does not, so use the full path.
function unpack(archive, folder, only) {
  const [command, args] = windows
    ? [join(process.env.SystemRoot ?? 'C:\\Windows', 'System32', 'tar.exe'), ['-xf', archive, '-C', folder, ...only]]
    : ['unzip', ['-o', '-q', archive, ...only, '-d', folder]];
  const run = spawnSync(command, args, { encoding: 'utf8' });
  if (run.status !== 0) fail(`Could not unpack ${archive}: ${run.stderr || run.error?.message}`);
  rmSync(archive);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { editor } = await setup(process.argv.includes('--again'));
  console.log(`Godot 4.8 is ready: ${editor}`);
}
