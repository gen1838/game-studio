// Contact sheet: node tests/qa/v3_sheet.mjs <build> <sheet name> <columns> <png names...>
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { writeFileSync, rmSync } from 'node:fs';
import { out } from './v3_kit.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const [name, cols, ...pics] = process.argv.slice(3);
const tmp = resolve(out, `_${name}.html`);
writeFileSync(tmp, `<body style="margin:8px;background:#ddd;font:14px sans-serif;display:grid;grid-template-columns:repeat(${cols},max-content);gap:10px">${pics.map((p) => `<div>${p}<br><img src="${pathToFileURL(resolve(out, p + '.png')).href}" style="max-width:700px;max-height:700px;border:1px solid red"></div>`).join('')}`);
const b = await chromium.launch(); const page = await b.newPage({ viewport: { width: 300, height: 300 } });
await page.goto(pathToFileURL(tmp).href);
const size = await page.evaluate(() => [document.documentElement.scrollWidth, document.documentElement.scrollHeight]);
await page.setViewportSize({ width: size[0], height: size[1] });
await page.screenshot({ path: `${out}/sheet-${name}.png` }); await b.close(); rmSync(tmp);
