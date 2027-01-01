// node fights.mjs <out> "<flight who how first last [gentle]>" ...   Builds once, so that every fight has the same files.
import { appendFileSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { gather, needEngine, runGame, testProgram, takeTurn, workspace } from '/home/user/game-studio/kitewake/tools/lib.mjs';
await needEngine();
const ws = workspace('kitewake/flights,kitewake/flight,kitewake/rules,kitewake/story,kitewake/pilots,kitewake/tests,kitewake/look,kitewake/sky');
const letGo = await takeTurn(ws);
// FROZEN=folder: everything from that copy except flight 3's file and the checks. Changes one thing at a time.
const sources = gather(ws);
const frozen = process.env.FROZEN;
if (frozen) for (const path of [...sources.keys()]) {
  if (/^(flight|pilots|rules|core|sky|story|flights)\//.test(path) && !process.env.CHANGED?.split(',').includes(path) && existsSync(`${frozen}/${path}`)) sources.set(path, readFileSync(`${frozen}/${path}`));
  else if (/^(flight|pilots|flights)\//.test(path) && !process.env.CHANGED?.split(',').includes(path)) sources.delete(path);
}
const t = await testProgram(ws, sources); letGo();
const [out, ...asked] = process.argv.slice(2);
writeFileSync(out, '');
for (const one of asked) {
  const [flight, who, how, first, last, gentle] = one.split(' ');
  for (let from = +first; from <= +last; from += 4) {
    process.env.KITEWAKE_FIGHTS = [flight, who, how, from, Math.min(from + 3, +last), gentle].filter(Boolean).join(' ');
    const r = await runGame(ws, t.exe, ['--', '--check=test_flights_fight.gd:test_table'], { timeout: 900000 });
    const lines = r.text.split('\n').filter((l) => /^(TABLE|FAIL|SCRIPT|Stopped| {5}\S)/.test(l));
    appendFileSync(out, (lines.length ? lines.join('\n') : `NOTHING for ${process.env.KITEWAKE_FIGHTS}: ${r.text.slice(-400)}`) + '\n');
  }
}
appendFileSync(out, 'DONE\n');
