import { needEngine, runGame, testProgram, takeTurn, workspace, explain } from './work/kitewake/tools/lib.mjs';
await needEngine();
const ws = workspace(); const letGo = await takeTurn(ws);
const t = await testProgram(ws); letGo();
const r = await runGame(ws, t.exe, ['--', `--check=${process.argv[2] ?? 'zz_b'}`], { timeout: 900000, window: true, size: '1280x720' });
console.log(r.text.split('\n').filter((l) => /^(MIRROR|NOTE|COUNT|FAIL|CHECKS|SCRIPT|ERROR|USER|Stopped)/.test(l) || /at:/.test(l)).slice(0, 60).join('\n'));
console.log(explain(r.text, ws));
