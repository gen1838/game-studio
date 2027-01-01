// run.mjs own <name> <test>... | series <at once> : one build, prints what the flights say
const K = '/tmp/claude-0/s/599889995537/scratchpad/lev15to18/kitewake';
const { gather, needEngine, runGame, takeTurn, testProgram, workspace } = await import(K + '/tools/lib.mjs');
import { appendFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
const L = '/tmp/claude-0/s/599889995537/scratchpad/l1518/';
const [mode, arg, ...tests] = process.argv.slice(2);
const ws = workspace(); await needEngine();
const letGo = await takeTurn(ws); const program = await testProgram(ws, gather(ws)); letGo();
writeFileSync(L + 'exe', program.exe);
if (mode === 'own') {
  for (const one of tests) {
    const start = Date.now();
    const run = await runGame(ws, program.exe, ['--', '--check=' + one], { timeout: 1500000 });
    appendFileSync(L + `log/${arg}.txt`, `== ${one}\n` + run.text.split('\n').filter((l) => /NOTE|FLOWN|CLOUDS|ERROR|FAIL|passed/.test(l)).join('\n') + `\nexit ${run.code} ${one} ${Math.round((Date.now() - start) / 1000)} s\n`);
  }
} else {
  const jobs = [], rows = new Map();
  for (const way of ['rocks', 'waits', 'open']) for (const who of ['clumsy', 'beginner', 'expert']) for (let n = 1; n <= 20; n++) jobs.push([`${way} ${who}`, n]);
  await Promise.all(Array.from({ length: Number(arg) }, async (_, lane) => { while (jobs.length) {
    const [line, n] = jobs.shift();
    Object.assign(process.env, { KITEWAKE_WHO: line, KITEWAKE_FIGHTS: '20', KITEWAKE_ONLY: String(n) }); // read at once by runGame
    const run = await runGame(ws, program.exe, ['--', '--check=test_flights_bank.gd:test_trying'], { home: join(ws.base, 'home18', String(lane)), timeout: 590000 });
    const said = run.text.split('\n').filter((l) => /^(FLOWN|FAIL|SCRIPT ERROR|ERROR)/.test(l)).join('\n') || `NOTHING SAID ${line} ${n}, code ${run.code}`;
    appendFileSync(L + 'log/18series.txt', said + '\n');
    const m = said.match(/: (\d+) s, ended (\w+).*falls (\d+)/);
    rows.set(line, [...(rows.get(line) ?? []), m ? { t: +m[1], won: m[2] === 'true', falls: +m[3], spoke: /140/.test(said.split('spoken')[1]) } : { won: false, falls: 0, broken: true }]);
  } }));
  for (const [line, all] of rows) {
    const t = all.filter((o) => o.won).map((o) => o.t).sort((a, b) => a - b);
    const mid = t.length ? (t[(t.length - 1) >> 1] + t[t.length >> 1]) / 2 : '-';
    console.log(`TABLE ${line}: won ${t.length}/${all.length}, median ${mid} s [${t}], falls ${all.reduce((s, o) => s + o.falls, 0)}, line 140 in ${all.filter((o) => o.spoke).length}, broken ${all.filter((o) => o.broken).length}`);
  }
}
