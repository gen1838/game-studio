import { needEngine, runGame, takeTurn, testProgram, workspace } from '/tmp/claude-0/s/599889995537/scratchpad/ownerset/kitewake/tools/lib.mjs';
const ws = workspace('sky,props,flights,look');
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
const run = await runGame(ws, exe, ['--', '--check='+process.argv[2]], { timeout: 400000 });
import('node:fs').then(f=>f.writeFileSync('/tmp/claude-0/s/599889995537/scratchpad/ans.txt',run.text)); console.log('exit',run.code)
