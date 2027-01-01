import { needEngine, runGame, takeTurn, testProgram, workspace } from '/tmp/claude-0/s/599889995537/scratchpad/env_newlook/kitewake/tools/lib.mjs';
const ws = workspace(null);
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
const run = await runGame(ws, exe, ['--', '--check=test_zz_cams.gd:'+(process.argv[2]??'test_mirror_pictures')], { window: true, size: '1600x900', timeout: 600000 });
console.log(run.text.split('\n').filter((l) => /MIRROR|ERROR|FAIL|passed|^     /.test(l)).slice(0,40).join('\n'), 'exit', run.code);
