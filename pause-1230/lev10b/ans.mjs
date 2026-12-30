import { needEngine, runGame, takeTurn, testProgram, workspace } from '/tmp/claude-0/s/599889995537/scratchpad/lev10b/kitewake/tools/lib.mjs';
const ws = workspace('');
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
const run = await runGame(ws, exe, ['--', '--check='+process.argv[2]], { timeout: 400000 });
import('node:fs').then(f=>f.writeFileSync('/tmp/claude-0/s/599889995537/scratchpad/lev10b/ans.txt',run.text)); console.log('exit',run.code)
