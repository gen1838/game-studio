import { needEngine, runGame, takeTurn, testProgram, workspace } from '/home/user/game-studio/kitewake/tools/lib.mjs';
const ws = workspace('kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/look/effects,kitewake/pilots,kitewake/props,kitewake/tests/test_zz_heavy.gd');
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
const run = await runGame(ws, exe, ['--', '--check=test_zz_heavy.gd:test_heavy'], { size: '640x360', timeout: 100000 });
console.log(run.text.split('\n').filter((l) => /COUNT|ERROR|FAIL|passed|^     /.test(l)).join('\n'), 'exit', run.code);
