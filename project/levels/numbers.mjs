// node project/levels/numbers.mjs <test_file.gd:test_name>[,...] : flies my flight checks and prints every flight's
// seconds, falls and knocks. kitewake/tools/test.mjs prints only what failed.
import { explain, needEngine, runGame, takeTurn, testProgram, workspace } from '../../kitewake/tools/lib.mjs';

await needEngine();
const ws = workspace();
const letGo = await takeTurn(ws);
const test = await testProgram(ws);
letGo();
let bad = 0;
for (const name of process.argv[2].split(',')) {
  const start = Date.now();
  const run = await runGame(ws, test.exe, ['--', `--check=${name}`], { timeout: 1_200_000, fps: 15 });
  const lines = run.text.split(/\r?\n/);
  console.log(`== ${name}, ${((Date.now() - start) / 1000).toFixed(0)} s, code ${run.code}`);
  console.log(lines.filter((line) => /^(FAIL|CHECKS|FLOWN|NOTE|TIME| {5}\S|Sky:)/.test(line)).join('\n'));
  console.log(explain(run.text, ws));
  if (run.code !== 0 || lines.some((line) => line.startsWith('FAIL')) || !lines.some((line) => /^TIME \d+ \S+ ok$/.test(line))) bad++;
}
console.log(bad ? `${bad} NOT PASSED` : 'all passed');
process.exit(bad ? 1 : 0);
