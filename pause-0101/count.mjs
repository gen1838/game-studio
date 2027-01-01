import { needEngine, runGame, takeTurn, testProgram, workspace } from '/home/user/game-studio/kitewake/tools/lib.mjs';
const ws = workspace('kitewake/sky,kitewake/flights,kitewake/story,kitewake/look,kitewake/look/effects,kitewake/props,kitewake/tests/test_sky_world.gd,kitewake/project.godot');
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
const run = await runGame(ws, exe, ['--', '--check=test_sky_world.gd:test_drawn_heaviest_places', '--every-place'], { window: true, size: process.argv[2] ?? '640x360', timeout: 600000 });
console.log(run.text.split('\n').filter((l) => /COUNT|ERROR|FAIL|passed|^     /.test(l)).join('\n'), 'exit', run.code);
