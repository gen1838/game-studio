// Plants known defects in copies of the game and confirms the acceptance suite catches each one.
// A healthy copy must pass, so false alarms count too. Usage: node evaluation/planted.mjs [case names]
// Naming cases runs only those and leaves the saved results alone.
import { execFile } from 'node:child_process';
import { cpSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { build } from '../game/build.mjs';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const runs = join(root, 'evaluation/runs');
const CASES = [
  { name: 'healthy', expect: null },
  { name: 'healthy-again', expect: null },
  { name: 'held-button-repeats', expect: 'A1', file: 'src/shell/input.js', from: ', dashPressed };', to: ", dashPressed: dashPressed || down('dash') };" },
  { name: 'early-press-is-queued', expect: 'A2', file: 'src/player/dash.js', from: "if (dash.cooldownTicks > 0) return emit('dash_rejected', { reason: 'recharging' });", to: "if (dash.cooldownTicks > 0) { dash.queued = true; return emit('dash_rejected', { reason: 'recharging' }); }", also: ['src/player/controller.js', 'if (input.dashPressed) tryDash', 'if (input.dashPressed || (dash.queued && dash.cooldownTicks === 0 && !(dash.queued = false))) tryDash'] },
  { name: 'dash-goes-through-walls', expect: 'A3', file: 'src/player/controller.js', from: 'const blocked = moveX(player, dashStep(dash, rules), rules);', to: 'const blocked = false; player.x += dashStep(dash, rules);' },
  { name: 'icon-fills-during-pause', expect: 'A4', file: 'src/ui/hud.js', from: 'const left = sim.dash.cooldownTicks, ready', to: "if (sim.dash.cooldownTicks === 120 || !globalThis.t0) globalThis.t0 = performance.now(); const left = sim.dash.cooldownTicks ? Math.max(1, 120 - (performance.now() - globalThis.t0) * 0.12) : 0, ready" },
  { name: 'restart-keeps-old-timer', expect: 'A5', file: 'src/world/sim.js', from: "    sim.dash = newDash();\n    sim.phase = 'playing';", to: "    sim.phase = 'playing';" },
  { name: 'gap-too-wide-to-cross', expect: 'A6', file: 'rules/DASH_RULES.json', from: '"x": 9.4,  "y": -6, "w": 3.2', to: '"x": 11.4, "y": -6, "w": 1.2' },
  { name: 'retry-press-also-dashes', expect: 'A7', file: 'src/shell/main.js', from: "if (action === 'dash' || action === 'confirm') { mainAction(); return true; }", to: "if (action === 'dash' || action === 'confirm') { mainAction(); return false; }" },
  { name: 'late-dash-hits-the-island', expect: 'A10', file: 'src/player/dash.js', from: 'if (!player.grounded) player.y = player.ledgeY;', to: '' },
  { name: 'held-key-closes-menus', expect: 'A12', file: 'src/shell/input.js', from: 'if (e.repeat) return e.preventDefault();', to: '' },
  { name: 'ready-icon-missing', expect: 'A8', file: 'index.html', from: '<path class="arrow"', to: '<path class="arrow" style="display:none"' },
  { name: 'false-victory-no-save', expect: 'A9', file: 'src/shell/save.js', from: '    store.setItem(KEY, JSON.stringify(next));\n    return { save: next, stored: store.getItem(KEY) === JSON.stringify(next) };', to: '    return { save: next, stored: true };' },
];

function plant(c) {
  const src = join(runs, c.name, 'game');
  cpSync(join(root, 'game'), src, { recursive: true });
  for (const [file, from, to] of [c.file && [c.file, c.from, c.to], c.also].filter(Boolean)) {
    const code = readFileSync(join(src, file), 'utf8');
    if (!code.includes(from)) throw new Error(`${c.name}: the line to break is no longer in ${file}. Update this case.`);
    writeFileSync(join(src, file), code.replace(from, () => to));
  }
  const page = join(runs, c.name, 'index.html');
  writeFileSync(page, build('test', src).html);
  return page;
}

async function run(c) {
  const page = plant(c), out = join(runs, c.name, 'evidence');
  await new Promise((done) => execFile(process.execPath, [join(root, 'tests/acceptance/run.mjs'), page, out], done));
  const failed = JSON.parse(readFileSync(join(out, 'acceptance.json'), 'utf8')).checks.filter((k) => k.status !== 'PASS').map((k) => k.id);
  const right = c.expect ? failed.includes(c.expect) : failed.length === 0;
  console.log(`${right ? 'OK   ' : 'WRONG'} ${c.name.padEnd(26)} expected ${c.expect ?? 'no failures'}, failed: ${failed.join(', ') || 'none'}`);
  return { name: c.name, expected: c.expect, failed, right };
}

const only = process.argv.slice(2);
rmSync(runs, { recursive: true, force: true });
mkdirSync(runs, { recursive: true });
const queue = CASES.filter((c) => !only.length || only.includes(c.name)), results = [];
await Promise.all([0, 1].map(async () => { while (queue.length) results.push(await run(queue.shift())); }));
const broken = results.filter((r) => r.expected), healthy = results.filter((r) => !r.expected);
const summary = {
  false_approvals: `${broken.filter((r) => !r.failed.length).length} of ${broken.length}`,
  caught_by_the_expected_check: `${broken.filter((r) => r.right).length} of ${broken.length}`,
  false_alarms: `${healthy.filter((r) => !r.right).length} of ${healthy.length}`,
};
if (!only.length) writeFileSync(join(root, 'evaluation/planted-results.json'), JSON.stringify({ at: new Date().toISOString(), ...summary, results: results.sort((a, b) => a.name.localeCompare(b.name)) }, null, 2) + '\n');
console.log(summary);
process.exit(results.every((r) => r.right) ? 0 : 1);
