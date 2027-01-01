import { needEngine, runGame, testProgram, takeTurn, workspace } from '/home/user/game-studio/kitewake/tools/lib.mjs';
import { writeFileSync } from 'node:fs';
await needEngine();
const ws = workspace('kitewake/flights,kitewake/flight,kitewake/rules,kitewake/sky,kitewake/ui');
const letGo = await takeTurn(ws); const t = await testProgram(ws); letGo();
const runs = await Promise.all([0, 1].map((n) => runGame(ws, t.exe, ['--', `--check=${process.argv[2]}`], { timeout: 80000, home: `${process.argv[3]}/home${n}` })));
runs.forEach((r, n) => { writeFileSync(`${process.argv[3]}/crash${n}.txt`, r.text); console.log(n, r.code, r.text.split('\n').filter((l) => /^(FAIL|CHECKS|FLOWN|SCRIPT|ERROR|WARN|Stopped|handle_crash|TIME)| {5}\S|\[\d+\]|signal/.test(l)).slice(0, 45).join('\n').slice(0, 5000)); });
