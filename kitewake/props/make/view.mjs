// node view.mjs <view.json> [--size 1920x1080] [--with /folder/of/more/glb] [--no-deck-lamps]: pictures of props in the game's engine, look and light.
// Builds a private copy in kitewake/.tools/own/props-view/ from the working tree's core, look, sky and props. By props.
import { readFileSync, readdirSync, mkdirSync } from 'node:fs';
import { join, resolve } from 'node:path';
import * as lib from '../../tools/lib.mjs';
const args = process.argv.slice(2);
const size = lib.option(args, '--size') ?? '1920x1080';
const more = lib.option(args, '--with');
const ws = { base: join(lib.tools, 'own', 'props-view'), own: ['core', 'look', 'look/effects', 'sky', 'flights', 'rules', 'flight', 'pilots', 'props', 'project.godot'] };
mkdirSync(ws.base, { recursive: true });
await lib.needEngine();
const files = lib.gather(ws);
const here = new URL('.', import.meta.url);
files.set('props/view.gd', readFileSync(new URL('view.gd', here)));
files.set('props/view.tscn', Buffer.from('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://props/view.gd" id="1"]\n[node name="View" type="Node3D"]\nscript = ExtResource("1")\n'));
if (more) for (const name of readdirSync(more).filter((one) => one.endsWith('.glb'))) files.set(`props/${name}`, readFileSync(join(more, name)));
if (args.includes('--no-deck-lamps')) { // the stand-in's own, where the picture shows the model
  const kit = files.get('sky/kit.gd').toString();
  const cut = kit.replace(/\tfor z: float in \[-l \* 0\.5, -l \* 0\.17[^\n]*\n(\t\t[^\n]*\n)+/, '');
  if (cut === kit) throw new Error('sky/kit.gd: the deck has no lamps of its own any more');
  files.set('sky/kit.gd', Buffer.from(cut));
}
files.set('project.godot', Buffer.from(files.get('project.godot').toString().replace('res://core/main.tscn', 'res://props/view.tscn')));
const letGo = await lib.takeTurn(ws);
const made = await lib.testProgram(ws, files);
letGo();
const run = await lib.runGame(ws, made.exe, ['--', `--view=${resolve(args[0])}`], { window: true, size, timeout: 100_000 });
console.log(run.text.split('\n').filter((line) => /draw calls|ERROR|rror:|at: /.test(line)).slice(0, 40).join('\n'));
process.exit(run.code || (run.errors.length ? 1 : 0));
