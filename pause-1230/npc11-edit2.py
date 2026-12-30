p='project/levels/flight-11/run.mjs'
s=open(p,newline='').read()
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a); s=s.replace(a,b)
r('''or "all" for the whole fights too]
''','''or "all" for the whole fights too] [minutes]
// With minutes it starts no new fight after that time and says "MORE"; the same command again goes on where it stopped, as long as the program is the same.
''')
r("import { appendFileSync, mkdirSync, writeFileSync }","import { appendFileSync, existsSync, mkdirSync, readFileSync, writeFileSync }")
r("only = ''] = process.argv","only = '', minutes = ''] = process.argv")
r("const out = resolve","const begun = Date.now();\nconst out = resolve")
r('''writeFileSync(file, `program ${program.id}, ${new Date().toISOString()}\\n`);
''','''const before = minutes && existsSync(file) ? readFileSync(file, 'utf8') : '';
const goesOn = before.startsWith(`program ${program.id},`);
if (!goesOn) writeFileSync(file, `program ${program.id}, ${new Date().toISOString()}\\n`);
''')
r('''  const parts = row.split(' ').slice(4);
''','''  keep(line, number, row, said);
}
function keep(line, number, row, said) {
  const parts = row.split(' ').slice(4);
''')
r("found.get(line).push({ seconds,","found.get(line).push({ number, seconds,")
r("sprung: Number(parts[5]) });","sprung: Number(parts[5]), hidings: said.filter((one) => one.startsWith(`HIDING ${line} ${number} `)) });")
r("/^(FLOWN|SERIES|","/^(FLOWN|HIDING|SERIES|")
r('''await Promise.all(Array.from({ length: Number(atOnce) }, async (_, lane) => { while (next < jobs.length) await''','''if (goesOn) {
  const said = before.split(/\\r?\\n/);
  for (let i = jobs.length - 1; i >= 0; i--) {
    const { line, number } = jobs[i];
    const row = said.find((one) => one.startsWith(`SERIES ${line} ${number} `));
    if (row) { keep(line, number, row, said); jobs.splice(i, 1); }
  }
}
const inTime = () => !minutes || Date.now() - begun < Number(minutes) * 60_000;
await Promise.all(Array.from({ length: Number(atOnce) }, async (_, lane) => { while (next < jobs.length && inTime()) await''')
r("const middle = (list)",'''if (next < jobs.length) { console.log(`MORE: ${jobs.length - next} fights left, the same command again`); process.exit(2); }
for (const all of found.values()) all.sort((x, y) => x.number - y.number);
const middle = (list)''')
r('''    appendFileSync(file, `${each}\\n`);
''','''    appendFileSync(file, `${each}\\n`);
    const hidings = all.flatMap((one) => one.hidings).map((one) => ({ far: Number(one.match(/: (\\d+) m/)[1]), rang: one.includes('rang yes'), sprang: one.endsWith('sprang yes') }));
    const sprang = hidings.filter((one) => one.sprang);
    const hid = `HIDINGS ${line}: ${hidings.length}, nearest start ${hidings.length ? Math.min(...hidings.map((one) => one.far)) : '-'} m, started under 250 m ${hidings.filter((one) => one.far < 250).length}; trap sprang ${sprang.length}, of these before the bell had rung ${sprang.filter((one) => !one.rang).length}`;
    console.log(hid);
    appendFileSync(file, `${hid}\\n`);
''')
r('''console.log(broken ?''','''// "After the series of 30 December": refusing must cost less hull than going, by the median.
const [goes, refuses] = ['clumsy goes', 'clumsy refuses'].map((line) => found.get(line) ?? []);
if (goes.length === 20 && refuses.length === 20) {
  const less = middle(goes.map((one) => one.lost)) - middle(refuses.map((one) => one.lost));
  const row = `LIMIT clumsy refuses, median hull lost less than clumsy goes by ${less}, at least 30: ${less >= 30 ? 'met' : 'MISSED'}`;
  console.log(row);
  appendFileSync(file, `${row}\\n`);
}
console.log(broken ?''')
open(p,'w',newline='').write(s)
