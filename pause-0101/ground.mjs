import { needEngine, runGame, takeTurn, testProgram, workspace } from '/home/user/game-studio/kitewake/tools/lib.mjs';
const ws = workspace('kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/look/effects,kitewake/pilots,kitewake/props,kitewake/tests/test_zz_ground.gd');
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
const run = await runGame(ws, exe, ['--', '--check=test_zz_ground.gd:test_ground'], { size: '640x360', timeout: 100000 });
console.log(run.text.split('\n').filter((l) => /LOCAL|MID|SPOT|^Z |ERROR|FAIL|passed|^     /.test(l)).join('\n'), 'exit', run.code);
