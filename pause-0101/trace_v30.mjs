import { explain, gather, needEngine, runGame, takeTurn, testProgram, workspace } from '/tmp/claude-0/s/599889995537/scratchpad/v30/kitewake/tools/lib.mjs';
await needEngine(); const ws = workspace(process.env.OWN ?? 'core,flight,pilots,rules'); const l = await takeTurn(ws); const test = await testProgram(ws, gather(ws)); l();
const run = await runGame(ws, test.exe, ['--', '--check=' + process.argv[2]], { home: '/tmp/claude-0/s/599889995537/scratchpad/home30', timeout: Number(process.env.KW_MS ?? 300000) });
console.log(explain(run.text, ws) || run.text.split(/\r?\n/).filter((x) => /^( {5}|FAIL|TIME|FLOWN|METAL|MAUD|TWELVE|NOTE|VESNA|FOLLOWER|FERGUS|RAID|LOST|TURN|TABLE)/.test(x)).join('\n'));
