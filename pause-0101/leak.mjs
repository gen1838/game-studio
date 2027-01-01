import { needEngine, runGame, takeTurn, testProgram, workspace } from '/home/user/game-studio/kitewake/tools/lib.mjs';
const ws = workspace('kitewake/sky,kitewake/flights,kitewake/story,kitewake/tests/test_sky_world.gd');
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
const run = await runGame(ws, exe, ['--verbose', '--', '--drive=/tmp/claude-0/s/599889995537/scratchpad/leak.json'], { window: false, timeout: 200000 });
console.log('LINES', run.text.split('\n').length, 'exit', run.code);
console.log(run.text.split('\n').filter((l) => /leak|ObjectDB|still in use|ERROR/i.test(l)).slice(0, 12).join('\n') || 'no leak reported');
