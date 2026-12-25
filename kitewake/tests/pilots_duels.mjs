// node kitewake/tests/pilots_duels.mjs [fights for each line, 7] [part of a line's name, like "beginner"] [barnaby or waits_above]
// Fights of simulated players against the first rival, Barnaby, or flight 3's second turn, without a screen: test_pilots_rival.gd:test_table.
import { rmSync } from 'node:fs';
import { join } from 'node:path';
import { explain, gather, needEngine, runGame, takeTurn, testProgram, workspace } from '../tools/lib.mjs';

await needEngine();
const ws = workspace('core,flight,pilots,rules');
const letGo = await takeTurn(ws);
const test = await testProgram(ws, gather(ws));
letGo();
process.env.KITEWAKE_DUELS = process.argv[2] ?? '7';
process.env.KITEWAKE_DUELS_ONLY = process.argv[3] ?? '';
process.env.KITEWAKE_DUELS_PILOT = process.argv[4] ?? '';
const home = join(ws.base, 'test', `duels-${process.pid}`);
const run = await runGame(ws, test.exe, ['--', '--check=test_pilots_rival.gd:test_table'], { home });
rmSync(home, { recursive: true, force: true });
console.log(explain(run.text, ws) || run.text.split(/\r?\n/).filter((line) => /^( {5}|FAIL|TIME)/.test(line)).join('\n'));
process.exit(run.code);
