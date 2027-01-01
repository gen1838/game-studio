import { needEngine, runGame, testProgram, takeTurn, workspace } from '/home/user/game-studio/kitewake/tools/lib.mjs';
import { writeFileSync } from 'node:fs';
await needEngine();
const own = process.argv[2] === '-' ? 'kitewake/flights,kitewake/flight,kitewake/rules,kitewake/sky,kitewake/ui' : process.argv[2];
const ws = workspace(own); const letGo = await takeTurn(ws); const t = await testProgram(ws); letGo();
let bad = 0, all = 0; const end = Date.now() + 85000;
const one = async (n) => { while (Date.now() < end) { const r = await runGame(ws, t.exe, ['--', `--check=${process.argv[3]}`], { timeout: 40000, home: `${process.argv[4]}/s${n}` }); all++; if (r.code) { bad++; writeFileSync(`${process.argv[4]}/start_bad${bad}.txt`, r.text); console.log('BAD', r.code, r.text.split('\n').filter((l) => /ERROR|crash|FAIL/.test(l)).slice(0, 4).join(' / ').slice(0, 600)); } } };
await Promise.all([one(0), one(1)]);
console.log(`${bad} of ${all} starts failed`);
