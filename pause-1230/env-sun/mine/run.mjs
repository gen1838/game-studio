const T = '/tmp/claude-0/s/599889995537/scratchpad/env-sun/set/tools/lib.mjs';
const { needEngine, runGame, takeTurn, testProgram, workspace } = await import(T);
const ws = workspace(null);
await needEngine();
const letGo = await takeTurn(ws);
const { exe } = await testProgram(ws); letGo();
for (const one of process.argv.slice(2)) {
  const run = await runGame(ws, exe, ['--', '--check=' + one], { window: true, size: '1280x720', timeout: 1500000 });
  console.log('== ' + one + '\n' + run.text.split('\n').filter((l) => /NOTE|ERROR|FAIL|passed|^     /.test(l)).slice(0, 120).join('\n') + '\nexit ' + run.code);
}
