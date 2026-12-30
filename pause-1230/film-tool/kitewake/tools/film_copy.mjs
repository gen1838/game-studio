// The copy of the game that films itself (decision D60): footage never shows Tam or a real kite. In this copy every kite
// and every pilot is a plain grey one from tools/film/, every portrait an empty grey picture, and people have no names.
// Nothing here changes the game. core/driver/film.gd looks again in the running scene.
import { createHash } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { crc32, deflateSync } from 'node:zlib';

const MODELS = 'look/models/';
const hash = (bytes) => createHash('sha256').update(bytes).digest('hex');

// An empty picture, 8-bit, grey.
export function greyPicture(size = 256) {
  const chunk = (type, data) => {
    const [head, tail] = [Buffer.alloc(8), Buffer.alloc(4)];
    head.writeUInt32BE(data.length);
    head.write(type, 4);
    tail.writeUInt32BE(crc32(Buffer.concat([head.subarray(4), data])));
    return Buffer.concat([head, data, tail]);
  };
  const about = Buffer.alloc(13);
  about.writeUInt32BE(size);
  about.writeUInt32BE(size, 4);
  about[8] = 8;
  const rows = Buffer.alloc((size + 1) * size, 150);
  for (let y = 0; y < size; y++) rows[y * (size + 1)] = 0;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', about), chunk('IDAT', deflateSync(rows)), chunk('IEND', Buffer.alloc(0))]);
}

// sources: path => bytes, as from gather(). folder: where the grey models are. Gives a new map, or says why not.
export function filmCopy(sources, folder) {
  const files = new Map(sources);
  const model = (name) => (existsSync(join(folder, `${name}.glb`)) ? readFileSync(join(folder, `${name}.glb`)) : null);
  const [kite, pilot, rival, rivalPilot] = ['film_kite', 'film_pilot', 'film_rival', 'film_rival_pilot'].map(model);
  if (!kite || !rival) throw new Error(`film_kite.glb or film_rival.glb is missing in ${folder}. Without them a film would show the real kite.`);
  const real = new Set();
  for (const [path, bytes] of sources) {
    if (path.startsWith(MODELS) && path.endsWith('.glb')) {
      real.add(hash(bytes));
      const own = /^tam(_|\.)/.test(path.slice(MODELS.length));
      // A person's far model goes: the grey one is light enough. Without a pilot of its own, the one in the kite's file flies.
      const other = path.endsWith('_far.glb') ? null : path.endsWith('_pilot.glb') ? (own ? pilot : rivalPilot) : own ? kite : rival;
      if (other) files.set(path, other);
      else files.delete(path);
      files.delete(`${path}.import`);
    } else if (path.startsWith('faces/') && path.endsWith('.png')) {
      real.add(hash(bytes));
      files.set(path, greyPicture());
    }
  }
  const change = (path, from, to) => {
    const text = files.get(path)?.toString() ?? '';
    if (!from.test(text)) throw new Error(`${path} no longer has ${from}. Bring tools/film_copy.mjs up to date.`);
    files.set(path, Buffer.from(text.replace(from, to)));
  };
  change('look/kite_model.gd', /^const CLOTHS := \{.*\}$/m, 'const CLOTHS := {"tam": ["#b8b8b8", "#8c8c8c"], "stand_in": ["#6e6e6e", "#505050"]}');
  change('look/kite_model.gd', /^const STAND_IN_TINT := .*$/m, 'const STAND_IN_TINT := Color.WHITE');
  // The pilot's kite is a middle grey, or it would be lost before white cloud. The dummy keeps his light one.
  change('look/kite_model.gd', /^(\tvar tint := STAND_IN_TINT if stand_in and manned else )Color\.WHITE$/m, '$1(Color(0.56, 0.56, 0.56) if person_id == "tam" else Color.WHITE)');
  // What the game colours by itself: dark edges and scraps of cloth. The pennant stays red: it is a signal of the game.
  for (const path of ['look/kite_ink.gdshader', 'look/kite_line.gdshader']) change(path, /vec3\(0\.72, 0\.50, 0\.58\) \+ vec3\(0\.05, 0\.02, 0\.05\)/, 'vec3(0.55) + vec3(0.03)');
  change('look/anime.gdshaderinc', /surface \* vec3\(0\.26, 0\.17, 0\.145\) \+ vec3\(0\.03, 0\.022, 0\.02\)/, 'surface * vec3(0.18) + vec3(0.024)');
  change('look/effects/marks.gd', /^const CLOTH: Array\[Color\] = .*$/m, 'const CLOTH: Array[Color] = [Color("b8b8b8"), Color("8c8c8c")]');
  // Cloud that writes its depth in advance keeps a thin rim of the background colour where MSAA smooths its edge, and sky and
  // sea are never drawn there. Written while it is drawn, what is behind it shows.
  change('sky/shaders/cloud.gdshader', /depth_prepass_alpha/, 'depth_draw_always');
  // Two turns of the same place, one with its jump in the south and one in the north: where one jumps the other is used, or
  // the bank of cloud in the south has a slit two pixels wide.
  change('sky/shaders/sky.gdshader', /^(\t*)float turn = atan\(v\.x, -v\.z\) \/ TAU;$/m, '$&\n$1turn = fwidth(turn) > fwidth(fract(turn)) + 0.0001 ? fract(turn) : turn;');
  // Necks are bent at places that only the real pilots have.
  change('look/kite_mesh.gd', /^const NECKS: Array\[String\] = .*$/m, 'const NECKS: Array[String] = []');
  // Only islands keep their names. Whoever is new in the list loses his by himself.
  const places = new Set([...Object.keys(JSON.parse(files.get('flights/map.json')).islands), 'halfloaf', 'long_breath', 'goat_island', 'goat', 'tally']);
  const names = JSON.parse(files.get('story/names.json'));
  for (const id of Object.keys(names)) if (!places.has(id)) names[id] = id === 'tam' ? 'the pilot' : id.startsWith('kite_') ? 'the kite' : 'the rival';
  files.set('story/names.json', Buffer.from(JSON.stringify(names)));
  const left = [...files].filter(([, bytes]) => real.has(hash(bytes))).map(([path]) => path);
  if (left.length) throw new Error(`A real model or portrait is still in the film copy: ${left.join(', ')}`);
  return files;
}
