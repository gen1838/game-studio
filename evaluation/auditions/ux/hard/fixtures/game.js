/* Underglow, rules only. Load with <script src="game.js"></script>; it makes one global, `game`.
 *
 * For working on the interface, add these to the address:
 *   ?shift=2      another shift (1 or 2)
 *   ?lang=long    a stand-in for our longer translations
 *   ?text=2       text size setting, 1 to 2
 *   ?calm=1       reduced motion setting
 *   ?hold=1       the clock stands still; call game.step(n) to move it n seconds
 */
(function () {
  'use strict';
  const T = window.UNDERGLOW_TEST || {};
  const q = new URLSearchParams(location.search);

  const SHIFTS = {
    1: {
      length: 420, power: 11, oxygen: 92,
      bays: [
        { id: 'b1', name: 'Kelp Vault', crop: 'kelp', growth: 96, power: 2 },
        { id: 'b2', name: 'Lantern Rows', crop: 'glowcap', growth: 40, power: 2 },
        { id: 'b3', name: 'Quiet Pool', crop: 'pearl', growth: 12, power: 1 },
        { id: 'b4', name: 'North Terrace', crop: 'kelp', growth: 71, power: 3 },
        { id: 'b5', name: 'Old Pump Room', crop: 'glowcap', growth: 0, power: 0 }
      ],
      crew: [
        { id: 'ren', name: 'Ren', at: 'b1' }, { id: 'odile', name: 'Odile', at: null },
        { id: 'tamsin', name: 'Tamsin', at: null }, { id: 'yusuf', name: 'Yusuf', at: 'b4' }
      ],
      stock: { kelp: 1 },
      orders: [
        { id: 'o1', to: 'Tern Island', crop: 'kelp', need: 2 },
        { id: 'o2', to: 'Research Buoy', crop: 'glowcap', need: 1 }
      ],
      events: [
        { at: 20, kind: 'leak', bay: 'b2', time: 60 }, { at: 70, kind: 'heat', bay: 'b4', time: 45 },
        { at: 110, kind: 'tired', crew: 'ren' }, { at: 150, kind: 'leak', bay: 'b1', time: 50 }
      ]
    },
    2: {
      length: 500, power: 12, oxygen: 70,
      bays: [
        { id: 'moss', name: 'Moss Gallery', crop: 'moss', growth: 88, power: 3 },
        { id: 'arch', name: 'The Arches', crop: 'pearl', growth: 55, power: 2 },
        { id: 'deep', name: 'Deep Shelf', crop: 'kelp', growth: 100, power: 1 },
        { id: 'warm', name: 'Warm Vents', crop: 'glowcap', growth: 30, power: 4 },
        { id: 'long', name: 'Long Corridor', crop: 'moss', growth: 5, power: 1 },
        { id: 'dome', name: 'Little Dome', crop: 'kelp', growth: 62, power: 1 }
      ],
      crew: [
        { id: 'ada', name: 'Ada', at: 'arch' }, { id: 'bram', name: 'Bram', at: 'arch' },
        { id: 'cleo', name: 'Cleo', at: null }, { id: 'idris', name: 'Idris', at: 'dome' }
      ],
      stock: { kelp: 0, moss: 1 },
      orders: [
        { id: 'p1', to: 'Whale Watch', crop: 'moss', need: 1 }, { id: 'p2', to: 'Tern Island', crop: 'kelp', need: 2 },
        { id: 'p3', to: 'Supply Barge', crop: 'pearl', need: 1 }
      ],
      events: [
        { at: 10, kind: 'heat', bay: 'warm', time: 55 }, { at: 16, kind: 'leak', bay: 'deep', time: 40 },
        { at: 22, kind: 'leak', bay: 'arch', time: 25 }, { at: 90, kind: 'tired', crew: 'ada' }
      ]
    }
  };
  const CROPS = { kelp: 'Ribbon kelp', glowcap: 'Glowcaps', pearl: 'Pearl beans', moss: 'Star moss' };

  // Stand-in translation: accented letters, longer words.
  const longText = T.translate || (s => {
    const map = { a: 'ä', e: 'é', i: 'ï', o: 'ö', u: 'ü', n: 'ñ', s: 'š', c: 'ç', y: 'ÿ' };
    return s.split(' ').map(w => {
      const x = w.replace(/[aeiounscy]/g, c => map[c]);
      return /[a-zA-Z]{3}/.test(w) ? x + 'änïñgéš'.slice(0, Math.max(2, Math.min(7, w.length - 1))) : x;
    }).join(' ');
  });
  const lang = T.lang || q.get('lang') || 'en';
  const tr = (s, v) => {
    let out = s.split(/(\{\w+\})/).map(p => /^\{\w+\}$/.test(p) || !p || lang === 'en' ? p : longText(p)).join('');
    for (const k in (v || {})) out = out.split('{' + k + '}').join(v[k]);
    return out;
  };

  const setting = { textScale: Number(T.text || q.get('text') || 1), calm: !!(T.calm || q.get('calm') === '1') };
  const listeners = new Set();
  let S, U, seq;
  const cfg = T.shift || SHIFTS[q.get('shift')] || SHIFTS[1];

  function begin() {
    seq = 0; U = [];
    S = {
      t: 0, phase: 'running', oxygen: cfg.oxygen,
      bays: cfg.bays.map(b => ({ ...b, trouble: null, closed: null })),
      crew: cfg.crew.map(c => ({ ...c })),
      stock: { ...cfg.stock }, orders: cfg.orders.map(o => ({ ...o, sent: false })), alerts: []
    };
    S.bays.forEach(b => { if (b.growth >= 100) raise({ kind: 'ready', bay: b.id }); });
  }
  const bay = id => S.bays.find(b => b.id === id), man = id => S.crew.find(c => c.id === id);
  const free = () => cfg.power - S.bays.reduce((n, b) => n + (b.closed ? 0 : b.power), 0);
  const drop = f => { S.alerts = S.alerts.filter(a => !f(a)); };
  function raise(a) { S.alerts.push({ id: 'a' + (++seq), left: null, ...a }); }

  function alertView(a) {
    const b = a.bay && tr(bay(a.bay).name), c = a.crew && man(a.crew).name;
    const [title, detail] = {
      leak: ['Leak in {b}', 'Get someone in there, then patch it.'],
      heat: ['{b} is overheating', 'Turn its power down to 1 or less.'],
      ready: ['{b} is ready to harvest', 'Harvest it to start the next crop.'],
      tired: ['{c} is worn out', 'Send them to the bunks for a rest.']
    }[a.kind];
    return {
      id: a.id, kind: a.kind, urgent: a.kind === 'leak' || a.kind === 'heat', bay: a.bay || null, crew: a.crew || null,
      secondsLeft: a.left, title: tr(title, { b, c }), detail: tr(detail)
    };
  }
  const status = b => b.closed || b.trouble || (b.growth >= 100 ? 'ready' : b.power ? 'growing' : 'idle');
  const STATUS = { growing: 'Growing', idle: 'No power', ready: 'Ready', leak: 'Leaking', heat: 'Too hot', flooded: 'Flooded', sealed: 'Sealed' };

  function view() {
    const left = Math.max(0, cfg.length - S.t), last = U[U.length - 1];
    return {
      phase: S.phase, timeLeft: left, timeText: Math.floor(left / 60) + ':' + String(left % 60).padStart(2, '0'),
      oxygen: Math.max(0, Math.round(S.oxygen)), power: { total: cfg.power, free: free() },
      bays: S.bays.map(b => ({
        id: b.id, name: tr(b.name), crop: tr(CROPS[b.crop]), growth: Math.min(100, Math.floor(b.growth)), power: b.closed ? 0 : b.power,
        status: status(b), statusText: tr(STATUS[status(b)]), crew: S.crew.filter(c => c.at === b.id).map(c => c.id)
      })),
      crew: S.crew.map(c => ({ id: c.id, name: c.name, bay: c.at, placeText: c.at ? tr(bay(c.at).name) : tr('Bunks') })),
      orders: S.orders.map(o => ({
        id: o.id, to: tr(o.to), crop: tr(CROPS[o.crop]), need: o.need, have: Math.min(o.need, S.stock[o.crop] || 0),
        sent: o.sent, canShip: !o.sent && (S.stock[o.crop] || 0) >= o.need
      })),
      alerts: S.alerts.map(alertView),
      undo: last && S.phase !== 'won' && S.phase !== 'lost' ? { text: tr(last.text, last.v()), secondsLeft: last.until - S.t } : null
    };
  }
  function tell() { const v = view(); listeners.forEach(f => { try { f(v); } catch (e) { console.error(e); } }); }

  function tick() {
    if (S.phase !== 'running') return;
    S.t++;
    for (const b of S.bays) {
      if (b.closed || b.trouble === 'leak' || b.growth >= 100) continue;
      const n = S.crew.filter(c => c.at === b.id).length;
      b.growth += b.power * (n ? 0.45 : 0.25) * (cfg.speed ?? 1);
      if (b.growth >= 100) { b.growth = 100; raise({ kind: 'ready', bay: b.id }); }
    }
    for (const e of cfg.events) if (e.at === S.t) {
      if (e.kind === 'tired') { raise({ kind: 'tired', crew: e.crew }); continue; }
      const b = bay(e.bay);
      if (b.closed || b.trouble) continue;
      b.trouble = e.kind;
      if (e.kind === 'heat') b.power = Math.max(b.power, Math.min(4, b.power + free(), 2));
      if (e.kind === 'heat' && b.power <= 1) { b.trouble = null; continue; }
      raise({ kind: e.kind, bay: e.bay, left: e.time });
    }
    for (const a of [...S.alerts]) if (a.left !== null && --a.left <= 0) {
      const b = bay(a.bay);
      b.closed = 'flooded'; b.trouble = null; b.growth = 0; S.oxygen -= 20;
      S.crew.forEach(c => { if (c.at === b.id) c.at = null; });
      drop(x => x.bay === a.bay);
      U = U.filter(u => u.bay !== a.bay);
    }
    S.oxygen -= S.bays.filter(b => b.trouble).length * 0.15;
    U = U.filter(u => u.until > S.t);
    if (S.oxygen <= 0 || S.t >= cfg.length) { S.phase = 'lost'; }
  }

  const no = (text, v) => ({ ok: false, reason: tr(text, v) });
  const remember = (text, v, back, bayId) => { U.push({ text, v, back, bay: bayId, until: S.t + 30 }); if (U.length > 5) U.shift(); };
  const nm = id => tr(bay(id).name);
  const shut = b => no('{b} is closed.', { b: tr(b.name) });
  const acts = {
    assign(c, id) {
      const m = man(c), from = m && m.at; id = id === 'rest' ? null : id || null;
      if (!m || (id && !bay(id))) return no('No such place.');
      if (from === id) return no('{c} is already there.', { c: m.name });
      if (id && bay(id).closed) return shut(bay(id));
      if (id && S.crew.filter(x => x.at === id).length >= 2) return no('{b} is full. Two people at most.', { b: nm(id) });
      m.at = id; if (!id) drop(a => a.crew === c);
      remember('Undo moving {c}', () => ({ c: m.name }), () => { m.at = from && !bay(from).closed ? from : null; });
      return { ok: true };
    },
    powerUp(id) {
      const b = bay(id); if (!b) return no('No such place.'); if (b.closed) return shut(b);
      if (b.power >= 4) return no('{b} is at full power.', { b: nm(id) });
      if (free() <= 0) return no('No spare power. Turn another bay down first.');
      b.power++; remember('Undo power to {b}', () => ({ b: nm(id) }), () => { b.power = Math.max(0, b.power - 1); }, id); return { ok: true };
    },
    powerDown(id) {
      const b = bay(id); if (!b) return no('No such place.'); if (b.closed) return shut(b);
      if (b.power <= 0) return no('{b} has no power to take.', { b: nm(id) });
      b.power--; if (b.trouble === 'heat' && b.power <= 1) { b.trouble = null; drop(a => a.kind === 'heat' && a.bay === id); }
      remember('Undo power to {b}', () => ({ b: nm(id) }), () => { if (free() > 0) b.power = Math.min(4, b.power + 1); }, id); return { ok: true };
    },
    harvest(id) {
      const b = bay(id); if (!b) return no('No such place.'); if (b.closed) return shut(b);
      if (b.trouble) return no('Fix {b} first.', { b: nm(id) });
      if (b.growth < 100) return no('{b} is still growing.', { b: nm(id) });
      b.growth = 0; S.stock[b.crop] = (S.stock[b.crop] || 0) + 1; drop(a => a.kind === 'ready' && a.bay === id);
      remember('Undo harvest of {b}', () => ({ b: nm(id) }), () => {
        if ((S.stock[b.crop] || 0) < 1) return; S.stock[b.crop]--; b.growth = 100; raise({ kind: 'ready', bay: id });
      }, id);
      return { ok: true };
    },
    repair(id) {
      const b = bay(id); if (!b) return no('No such place.'); if (b.closed) return shut(b);
      if (b.trouble !== 'leak') return no('Nothing to patch in {b}.', { b: nm(id) });
      if (!S.crew.some(c => c.at === id)) return no('Nobody is in {b}. Send someone first.', { b: nm(id) });
      b.trouble = null; drop(a => a.kind === 'leak' && a.bay === id); return { ok: true };
    },
    seal(id) {
      const b = bay(id); if (!b) return no('No such place.'); if (b.closed) return shut(b);
      const was = { ...b }, who = S.crew.filter(c => c.at === id), al = S.alerts.filter(a => a.bay === id);
      b.closed = 'sealed'; b.trouble = null; b.growth = 0; who.forEach(c => { c.at = null; }); drop(a => a.bay === id);
      remember('Undo sealing {b}', () => ({ b: nm(id) }), () => {
        Object.assign(b, was, { power: Math.min(was.power, free()) }); who.forEach(c => { if (!c.at) c.at = id; }); S.alerts.push(...al);
      });
      return { ok: true };
    },
    ship(id) {
      const o = S.orders.find(x => x.id === id); if (!o || o.sent) return no('That order has gone.');
      if ((S.stock[o.crop] || 0) < o.need) return no('Not enough {c} yet.', { c: tr(CROPS[o.crop]) });
      S.stock[o.crop] -= o.need; o.sent = true; U = []; if (S.orders.every(x => x.sent)) S.phase = 'won'; return { ok: true };
    },
    undo() { const u = U.pop(); if (!u) return no('Nothing to undo.'); u.back(); return { ok: true }; }
  };

  const game = {
    get state() { return view(); },
    get settings() { return { ...setting }; },
    subscribe(f) { listeners.add(f); return () => listeners.delete(f); },
    t: (key, english, values) => tr(String(english), values),
    pause(on) { if (S.phase === 'running' || S.phase === 'paused') { S.phase = on ? 'paused' : 'running'; T.log && T.log('pause', [on], true); tell(); } return { ok: true }; },
    restart() { begin(); T.log && T.log('restart', [], true); tell(); return { ok: true }; },
    step(n) { for (let i = 0; i < (n || 1); i++) { tick(); tell(); } },
    setSettings(s) { Object.assign(setting, s); tell(); }
  };
  for (const k in acts) game[k] = (...a) => {
    const over = S.phase === 'won' || S.phase === 'lost';
    const r = over ? no('The shift is over.') : acts[k](...a);
    T.log && T.log(k, a, r.ok); tell(); return r;
  };
  begin();
  window.game = Object.freeze(game);
  if (!(T.hold || q.get('hold') === '1')) setInterval(() => game.step(1), 1000);
})();
