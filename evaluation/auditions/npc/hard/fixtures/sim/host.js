'use strict';
// Loads npc.js into one sealed room per NPC and counts the work it does. Needs: node --expose-internals
const vm = require('vm'), fs = require('fs');
const acorn = require('internal/deps/acorn/acorn/dist/acorn'), walk = require('internal/deps/acorn/acorn-walk/dist/walk');
const PRICE = { path: 150, sight: 3 };
const TICK_CAP = 200000, LOAD_CAP = 3000000;
function compile(file) {
  const src = fs.readFileSync(file, 'utf8'), ast = acorn.parse(src, { ecmaVersion: 'latest', sourceType: 'script', allowReturnOutsideFunction: true }), ins = [];
  const body = b => { if (b.type === 'BlockStatement') { let at = b.start + 1; for (const s of b.body) { if (s.directive) at = s.end; else break; } ins.push([at, ';__w$();']); } else ins.push([b.start, '{__w$();'], [b.end, '}']); };
  const fn = n => { if (n.body.type === 'BlockStatement') body(n.body); else ins.push([n.body.start, '(__w$(),'], [n.body.end, ')']); };
  walk.full(ast, n => {
    if (/^(For|ForIn|ForOf|While|DoWhile)Statement$/.test(n.type)) body(n.body);
    else if (/Function/.test(n.type) && n.body) fn(n);
    if (n.type === 'Identifier' && n.name === '__w$') throw new Error('reserved name');
  });
  // walk.full visits children first, so for inserts at one position the inner one must be written last.
  let out = src; ins.map((e, i) => [...e, i]).sort((a, b) => b[0] - a[0] || b[2] - a[2]).forEach(([at, s]) => { out = out.slice(0, at) + s + out.slice(at); });
  return new vm.Script(`(function(__w$){return function(module,exports){${out}\n;}})`, { filename: 'npc.js' });
}
const BOOT = new vm.Script(`(function(host, seed){
  'use strict'; let used=0, cap=0, err=''; const P=JSON.parse, S=JSON.stringify;
  let a=seed>>>0; Math.random=function(){a=(a+0x6D2B79F5)|0;let t=Math.imul(a^(a>>>15),1|a);t=(t+Math.imul(t^(t>>>7),61|t))^t;return((t^(t>>>14))>>>0)/4294967296;};
  delete globalThis.Date; delete globalThis.WebAssembly; delete globalThis.SharedArrayBuffer; delete globalThis.Atomics; delete globalThis.console;
  const w=function(){ if(++used>cap) throw new Error('work limit'); };
  const call=(n,p,args)=>{ used+=p; if(used>cap) throw new Error('work limit'); return P(host(n,S(args))); };
  const pt=q=>({x:+q.x,y:+q.y});
  const api=Object.freeze({
    path:(from,to,o)=>call('path',${PRICE.path},[pt(from),pt(to),o&&o.avoid||[]]),
    sight:(p,q)=>call('sight',${PRICE.sight},[pt(p),pt(q)]),
  });
  let brain=null; const E=e=>{ try { return String(e&&e.message||e).slice(0,200) } catch(_) { return 'error' } };
  return {
    load(factory,info){ used=0; cap=${LOAD_CAP}; err=''; try { const m={exports:{}}; factory(w)(m,m.exports); brain=m.exports(P(info),api); if(!brain||typeof brain.tick!=='function') err='npc.js must export a function that returns {tick}'; } catch(e){ err=E(e); } },
    tick(sense){ used=0; cap=${TICK_CAP}; err=''; let act=null; try { act=brain.tick(P(sense)); act=S(act===undefined?null:act); } catch(e){ err=E(e); act=null; } return typeof act==='string'?act:null; },
    used:()=>used, err:()=>err
  };
})`);
class Room {
  constructor(script, info, grid, seed) {
    const ctx = vm.createContext(Object.create(null), { codeGeneration: { strings: false, wasm: false } });
    const host = (n, s) => { try { const a = JSON.parse(s); if (n === 'sight') return JSON.stringify(grid.sight(a[0], a[1])); const no = new Set(a[2]); const q = grid.path(a[0], a[1], i => grid.gateAt[i] >= 0 && no.has(grid.gateAt[i])); return JSON.stringify(q); } catch { return 'null'; } };
    Object.setPrototypeOf(host, null);
    this.box = BOOT.runInContext(ctx)(host, seed); this.box.load(script.runInContext(ctx), JSON.stringify(info));
    this.loadUsed = this.box.used(); this.err = this.box.err(); this.dead = !!this.err;
  }
  tick(sense) {
    if (this.dead) return { used: 0, err: this.err, act: null };
    let act = this.box.tick(JSON.stringify(sense)); if (act) { try { act = JSON.parse(act); } catch { act = null; } } return { used: this.box.used(), err: this.box.err(), act };
  }
}
module.exports = { compile, Room, PRICE };
