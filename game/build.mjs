// Builds one self-contained HTML file. Usage: node game/build.mjs test|production <outfile>
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));

export function build(target, src = here) {
  if (!['test', 'production'].includes(target)) throw new Error('Target must be test or production');
  const seen = new Set();
  const parts = [];
  const add = (file) => {
    if (seen.has(file)) return;
    seen.add(file);
    let code = readFileSync(file, 'utf8');
    if (target === 'production') code = code.replace(/\/\* TEST-ONLY \*\/[\s\S]*?\/\* END-TEST-ONLY \*\//g, '');
    code = code.replace(/^import .* from '(.+)';\n/gm, (_, path) => {
      if (!(target === 'production' && path.endsWith('/testhook.js'))) add(resolve(dirname(file), path));
      return '';
    });
    // Each file gets its own scope, so two files can use the same private names.
    const names = [...code.matchAll(/^export (?:function|const) (\w+)/gm)].map((m) => m[1]);
    code = code.replace(/^export /gm, '');
    parts.push(names.length ? `const { ${names.join(', ')} } = (() => {\n${code}\nreturn { ${names.join(', ')} };\n})();` : code);
  };
  add(join(src, 'src/shell/main.js'));
  const rules = JSON.stringify(JSON.parse(readFileSync(join(src, 'rules/DASH_RULES.json'), 'utf8')));
  const style = readFileSync(join(src, 'style.css'), 'utf8');
  const page = readFileSync(join(src, 'index.html'), 'utf8');
  const code = parts.join('\n');
  const id = target + '-' + createHash('sha256').update([rules, style, page, code].join('\0')).digest('hex').slice(0, 12);
  const script = `{\nglobalThis.BUILD_ID = '${id}';\nglobalThis.DASH_RULES = ${rules};\n${code}\n}`;
  return { id, html: page.replace('/*STYLE*/', () => style).replace('/*SCRIPT*/', () => script) };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const [target, out] = process.argv.slice(2);
  const { id, html } = build(target);
  mkdirSync(dirname(resolve(out)), { recursive: true });
  writeFileSync(out, html);
  console.log(id);
}
