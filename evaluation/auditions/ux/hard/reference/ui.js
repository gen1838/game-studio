(() => {
  'use strict';
  const $ = s => document.querySelector(s), t = game.t;
  const app = $('#app'), pin = $('#pin'), oxy = $('#oxy'), alarm = $('#alarm'), act = $('#act'), alt = $('#alt'), un = $('#un'), main = $('#main'), panel = $('#panel'), toast = $('#toast'), say = $('#say');
  let S = game.state, open = null, toastLeft = 0, seenAlerts = new Set(), last = null, pinMin = 0, acting = false, deck = null, tight = false, home = null, cameFrom = null, device = 'key';

  const ICON = {
    warn: '<path d="M12 3 2 21h20zM12 10v5M12 18v.1"/>', drop: '<path d="M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z"/>', heat: '<path d="M10 4a2 2 0 0 1 4 0v9a4.500 4.500 0 1 1-4 0zM12 9v8"/>',
    ripe: '<path d="m4 13 5 5L20 6"/>', grow: '<path d="M12 21v-9M12 12c0-4 3-6 7-6 0 4-3 6-7 6zM12 15c0-3-2-5-6-5 0 3 2 5 6 5z"/>', bolt: '<path d="M13 2 5 13h6l-1 9 8-12h-6z"/>', person: '<circle cx="12" cy="7" r="4"/><path d="M4 21c0-5 3-8 8-8s8 3 8 8"/>',
    bed: '<path d="M3 5v14M3 16h18v3M21 16v-3a3 3 0 0 0-3-3h-8v6"/>', shut: '<circle cx="12" cy="12" r="9"/><path d="m6 6 12 12"/>', air: '<circle cx="8" cy="14" r="5"/><circle cx="17" cy="8" r="3.500"/><circle cx="18" cy="18" r="2"/>', clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>', undo: '<path d="M8 5 4 9l4 4M4 9h9a6 6 0 0 1 0 12H9"/>', idle: '<path d="M6 12h12"/>'
  };
  const CROP = ['<path d="M12 22c-3-4 3-6 0-10s3-6 0-10M8 18c-2-1-3-3-3-5M16 12c2-1 3-3 3-5"/>', '<path d="M4 12a8 7 0 0 1 16 0zM10 12v7a2 2 0 0 0 4 0v-7"/>', '<path d="M5 19C5 9 11 4 19 5c1 8-4 14-14 14z"/><circle cx="10" cy="14" r="1.500"/><circle cx="14" cy="10" r="1.500"/>', '<path d="M12 3v18M4 7l16 10M20 7 4 17"/>'];
  const svg = p => `<svg viewBox="0 0 24 24" aria-hidden="true">${p}</svg>`, crops = [], cropIcon = c => { let i = crops.indexOf(c); if (i < 0) i = crops.push(c) - 1; return svg(CROP[i % CROP.length]); };
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

  // Nodes are made once and kept. Only what changed is touched.
  const kept = new Map();
  function el(key, parent, tag, cls) {
    let n = kept.get(key);
    if (!n) { n = document.createElement(tag || 'div'); if (cls) n.className = cls; if (tag === 'button') n.type = 'button'; kept.set(key, n); }
    if (parent && n.parentNode !== parent) parent.append(n);
    return n;
  }
  const html = (n, s) => { if (n._h !== s) { n._h = s; n.innerHTML = s; } };
  const attr = (n, k, v) => { if (v == null) n.removeAttribute(k); else if (n.getAttribute(k) !== String(v)) n.setAttribute(k, v); };
  const read = (n, name, s) => { attr(n, 'data-readout', name); html(n, s); };
  function button(n, control, label, name, reveals) { attr(n, 'data-control', control); attr(n, 'data-reveals', reveals || null); if (label != null) html(n, label); attr(n, 'aria-label', name); n.hidden = false; return n; }

  const bayOf = id => S.bays.find(b => b.id === id), over = () => S.phase === 'won' || S.phase === 'lost', closed = b => b.status === 'sealed' || b.status === 'flooded', bad = b => b.status === 'leak' || b.status === 'heat';
  const topAlert = () => S.alerts.filter(a => a.urgent).sort((a, b) => a.secondsLeft - b.secondsLeft)[0];
  const worn = c => S.alerts.some(a => a.kind === 'tired' && a.crew === c.id);
  const L = {
    send: (c, b) => t('ui.sendTo', 'Send {c} to {b}', { c: c.name, b: b.name }), rest: c => t('ui.toRest', 'Send {c} to the bunks', { c: c.name }), patch: b => t('ui.patchIn', 'Patch {b}', { b: b.name }), harvest: b => t('ui.harvestIn', 'Harvest {b}', { b: b.name }),
    less: b => t('ui.lessIn', 'Less power to {b}', { b: b.name }), more: b => t('ui.moreIn', 'More power to {b}', { b: b.name }), ship: o => t('ui.shipTo', 'Ship {c} to {o}', { c: o.crop, o: o.to })
  };
  // Best person for a bay: resting and fresh, then working, then worn, last someone already fighting trouble.
  const rank = c => { const b = c.bay && bayOf(c.bay); return (b && bad(b) ? 4 : 0) + (worn(c) ? 2 : 0) + (b ? 1 : 0); };
  const best = b => S.crew.filter(c => c.bay !== b.id).sort((x, y) => rank(x) - rank(y))[0];

  function helper(a) {
    const b = bayOf(a.bay);
    if (a.kind === 'heat') return ['power-down:' + b.id, L.less(b), t('ui.less', 'Less power')];
    if (b.crew.length) return ['repair:' + b.id, L.patch(b), t('ui.patch', 'Patch')];
    const c = best(b); return [`assign:${c.id}:${b.id}`, L.send(c, b), t('ui.send', 'Send {c}', { c: c.name })];
  }
  function next() {
    const o = S.orders.find(o => o.canShip); if (o) return ['ship:' + o.id, L.ship(o), t('ui.ship', 'Ship')];
    const b = S.bays.find(b => b.status === 'ready'); if (b) return ['harvest:' + b.id, L.harvest(b), t('ui.harvest', 'Harvest')];
    const c = S.crew.find(c => c.bay && worn(c)); return c ? [`assign:${c.id}:rest`, L.rest(c), t('ui.restShort', 'Rest {c}', { c: c.name })] : null;
  }

  function drawPin() {
    fit();
    const a = over() ? null : topAlert(), job = over() ? null : a ? helper(a) : next();
    read(oxy, 'oxygen', tight ? `<span>O₂</span> <b>${S.oxygen}</b>` : `${svg(ICON.air)}<span>${esc(t('ui.oxygen', 'Oxygen'))}</span> <b>${S.oxygen}</b>`);
    pin.classList.toggle('urgent', !!a); pin.classList.toggle('quiet', !a);
    if (a) read(alarm, 'alert:' + a.id, `<span class="secs">${a.secondsLeft} s</span>${esc(a.title)}`);
    else { attr(alarm, 'data-readout', null); html(alarm, esc(S.phase === 'paused' ? t('ui.paused', 'Paused. Plans can still be made.') : over() ? t('ui.over', 'The shift is over.') : job && !tight ? t('ui.next', 'All calm. Next useful job:') : t('ui.quiet', 'All calm.'))); }
    if (!job) { act.classList.add('ghost'); attr(act, 'data-control', null); html(act, '–'); }
    else { act.classList.remove('ghost'); act.classList.toggle('go', !a); act.classList.toggle('fix', !!a); const w = esc(tight && (a || app.classList.contains('big')) ? job[2] : job[1]); button(act, job[0], w, job[1]); }
    const lonely = a && a.kind === 'leak' && !bayOf(a.bay).crew.length;
    if (lonely) { const b = bayOf(a.bay); alt.dataset.bay = b.id; button(alt, null, svg(ICON.person) + '?', t('ui.other', 'Choose someone else for {b}', { b: b.name }), `assign:*:${b.id} seal:${b.id}`); alt.classList.remove('ghost'); }
    else { alt.classList.add('ghost'); attr(alt, 'data-reveals', null); delete alt.dataset.bay; }
    un.hidden = !tight; un.classList.toggle('ghost', !S.undo); if (S.undo) button(un, 'undo', svg(ICON.undo), S.undo.text), un.hidden = !tight; else attr(un, 'data-control', null), html(un, svg(ICON.undo));
    const h = pin.offsetHeight; // may grow, never shrinks, so nothing below it jumps
    if (h > pinMin) { const d = h - pinMin; pinMin = h; pin.style.minHeight = h + 'px'; if (main.scrollTop > 0) main.scrollTop += d; }
  }
  function reserve() {
    fit(); app.classList.remove('compact');
    pinMin = 0; pin.style.minHeight = '';
    const long = [...S.bays].sort((a, b) => b.name.length - a.name.length)[0], who = [...S.crew].sort((a, b) => b.name.length - a.name.length)[0], was = [pin.className, alarm.innerHTML, act.innerHTML, act.className];
    pin.className = 'urgent'; alarm.innerHTML = `<span class="secs">60 s</span>${esc(t('ui.m1', '{b} is overheating', { b: long.name }))}`; act.className = 'fix'; act.innerHTML = esc(tight ? t('ui.less', 'Less power') : L.less(long)); pinMin = pin.offsetHeight; act.innerHTML = esc(tight ? t('ui.send', 'Send {c}', { c: who.name }) : L.send(who, long)); pinMin = Math.max(pinMin, pin.offsetHeight);
    [pin.className, alarm.innerHTML, act.innerHTML, act.className] = was; pin.style.minHeight = pinMin + 'px';
  }

  function drawTools() {
    const p = $('#tools');
    read(el('time', p, 'span'), 'time-left', `${svg(ICON.clock)} ${S.phase === 'paused' ? esc(t('ui.pausedAt', 'Paused')) : tight ? '' : esc(t('ui.time', 'Time left'))} <b>${S.timeText}</b>`);
    read(el('free', p, 'span'), 'power-free', `${svg(ICON.bolt)} ${esc(t('ui.spare', 'Spare power'))} <b>${S.power.free}</b>`);
    const slot = el('undoSlot', p, 'div'); slot.id = 'undoSlot';
    const ub = el('undo', slot, 'button');
    if (S.undo) { button(ub, 'undo', `${svg(ICON.undo)} ${esc(S.undo.text)}`, S.undo.text); attr(ub, 'data-pad-jump', '2'); attr(ub, 'data-key-jump', 'u'); } else ub.hidden = true;
    const pb = el('pause', p, 'button'), pl = S.phase === 'paused' ? t('ui.resume', 'Resume') : t('ui.pause', 'Pause'); button(pb, 'pause', esc(pl), pl); pb.hidden = over(); pb.classList.toggle('go', S.phase === 'paused');
  }

  function fit() {
    const rem = parseFloat(getComputedStyle(document.documentElement).fontSize), d = innerWidth / rem >= 74 && innerHeight / rem >= 42;
    tight = innerWidth / rem < 45; app.classList.toggle('tight', tight); app.classList.toggle('big', game.settings.textScale > 1.3);
    if (d === deck) return; deck = d; $('#bays').textContent = ''; $('#bays').classList.toggle('rows', !d); app.classList.toggle('deck', d);
    for (const k of [...kept.keys()]) if (k.startsWith('bay')) kept.delete(k);
  }
  const ST = { leak: 'drop', heat: 'heat', ready: 'ripe', growing: 'grow', idle: 'idle', flooded: 'shut', sealed: 'shut' };
  const reveals = b => [`assign:*:${b.id}`, `seal:${b.id}`, ...b.crew.map(c => `assign:${c}:rest`)].join(' ');
  function drawBays() {
    fit();
    for (const b of S.bays) {
      const k = 'bay' + b.id, c = el(k, $('#bays'), 'section', 'bay'), shut = closed(b), names = b.crew.map(id => S.crew.find(c => c.id === id).name).join(', ');
      c.dataset.bay = b.id; c.classList.toggle('bad', bad(b)); c.classList.toggle('ripe', b.status === 'ready'); c.classList.toggle('shut', shut); c.style.setProperty('--fill', shut ? '0%' : b.growth + '%');
      const st = `${svg(ICON[ST[b.status]])} ${esc(b.statusText)}`, pw = `${svg(ICON.bolt)}${b.power}`, crewName = t('ui.manageIn', 'Choose crew for {b}, or seal it. Inside now: {n}', { b: b.name, n: b.crew.length });
      let box, m;
      if (deck) {
        const pl = el(k + 'pl', c, 'div', 'plant'); html(pl, cropIcon(b.crop)); pl.style.height = shut ? '0' : 25 + b.growth * 0.6 + '%';
        html(el(k + 'n', c, 'div', 'nm'), `${cropIcon(b.crop)} ${esc(b.name)}`);
        const i = el(k + 'i', c, 'div', 'info');
        read(el(k + 's', i, 'span', 'st'), 'bay-status:' + b.id, st);
        const r = el(k + 'r', i, 'div'); read(el(k + 'g', r, 'span', 'num'), 'bay-growth:' + b.id, b.growth + '%'); if (!kept.has(k + 'gap')) { el(k + 'gap', r, 'span').textContent = '  '; }
        read(el(k + 'p', r, 'span'), 'bay-power:' + b.id, pw);
        html(el(k + 'w', i, 'div', 'soft'), names ? svg(ICON.person) + ' ' + esc(names) : b.status === 'leak' ? esc(t('ui.nobody', 'Nobody inside')) : '');
        box = el(k + 'b', c, 'div', 'col'); m = el(k + 'm', box, 'button'); button(m, null, `${svg(ICON.person)} ${b.crew.length}/2`, crewName, reveals(b));
      } else {
        m = el(k + 'm', c, 'button', 'open'); attr(m, 'data-reveals', shut ? null : reveals(b)); attr(m, 'aria-label', shut ? null : `${b.name}, ${b.statusText}, ${b.growth}%. ${crewName}`);
        html(el(k + 'n', m, 'span', 'nm'), `${esc(b.name)}${b.crew.length ? ' ' + svg(ICON.person).repeat(b.crew.length) : ''}`);
        read(el(k + 's', m, 'span', 'st'), 'bay-status:' + b.id, st); read(el(k + 'g', m, 'span', 'num'), 'bay-growth:' + b.id, b.growth + '%'); read(el(k + 'p', m, 'span'), 'bay-power:' + b.id, pw);
        box = el(k + 'b', c, 'div', 'btns');
      }
      const slot = deck ? kept.get(k + 'i') : box, go = el(k + 'go', slot, 'button'), show = b.status === 'leak' || b.status === 'ready', icon = b.status === 'leak' ? 'drop' : 'ripe';
      go.className = b.status === 'leak' ? 'fix' : 'go';
      const alone = b.status === 'leak' && !b.crew.length; if (alone) go.className += ' wait';
      const word = b.status === 'leak' ? t('ui.patch', 'Patch') : t('ui.harvest', 'Harvest');
      if (show) button(go, (b.status === 'leak' ? 'repair:' : 'harvest:') + b.id, deck ? esc(word) : svg(ICON[icon]), b.status === 'leak' ? L.patch(b) : L.harvest(b));
      else attr(go, 'data-control', null), html(go, '–');
      go.classList.toggle('ghost', !show);
      const dn = button(el(k + 'dn', box, 'button'), 'power-down:' + b.id, svg(ICON.bolt) + '−', L.less(b)), up = button(el(k + 'up', box, 'button'), 'power-up:' + b.id, svg(ICON.bolt) + '+', L.more(b));
      dn.hidden = up.hidden = shut; if (deck) m.hidden = shut; else m.disabled = shut; if (shut) go.hidden = true; else go.hidden = false;
    }
  }

  function drawOrders() {
    const s = $('#orders'); html(el('oh', s, 'h2'), esc(t('ui.orders', 'Orders'))); const box = el('ol', s, 'div', 'cards'); let first = true;
    for (const o of S.orders) {
      const r = el('or' + o.id, box, 'div', 'order');
      read(el('ord' + o.id, r, 'div'), 'order:' + o.id, o.sent ? `${svg(ICON.ripe)} ${esc(o.to)} <span class="soft">${esc(t('ui.sent', 'Sent'))}</span>` : `<b>${esc(o.to)}</b><br>${cropIcon(o.crop)} ${esc(o.crop)} <b>${o.have}/${o.need}</b>`);
      const b = el('ship' + o.id, r, 'button', 'go'); const can = o.canShip && !over();
      if (can) button(b, 'ship:' + o.id, esc(t('ui.ship', 'Ship')), L.ship(o)); else b.hidden = true;
      attr(b, 'data-pad-jump', can && first ? '4' : null); attr(b, 'data-key-jump', can && first ? 'o' : null); if (can) first = false;
    }
    return first;
  }
  function drawCrew(jump) {
    const s = $('#crew'); html(el('ch', s, 'h2'), esc(t('ui.crew', 'Crew'))); const box = el('cl', s, 'div', 'cards'), free = [...S.crew].sort((a, b) => rank(a) - rank(b))[0];
    for (const c of S.crew) {
      const b = el('crew' + c.id, box, 'button'); b.classList.toggle('idle', !c.bay); b.disabled = over();
      attr(b, 'data-reveals', `assign:${c.id}:*`); attr(b, 'aria-label', t('ui.where', 'Choose where {c} works. Now: {p}', { c: c.name, p: c.placeText }));
      read(el('cw' + c.id, b, 'div'), 'crew:' + c.id, `${svg(ICON[c.bay ? 'person' : 'bed'])} <b>${esc(c.name)}</b>${worn(c) ? ' · ' + esc(t('ui.worn', 'worn out')) : ''}<br><span class="soft">${esc(c.placeText)}</span>`);
      attr(b, 'data-pad-jump', jump && c === free ? '4' : null); attr(b, 'data-key-jump', jump && c === free ? 'o' : null);
    }
  }
  function drawLog() {
    const box = $('#log'), top = topAlert(), want = new Set();
    for (const a of S.alerts) if (a !== top) { want.add('al' + a.id); read(el('al' + a.id, box, 'div', a.urgent ? 'hot' : 'soft'), 'alert:' + a.id, (a.urgent ? `${svg(ICON.warn)} ` : '') + esc(a.title) + (a.secondsLeft == null ? '' : ` · ${a.secondsLeft} s`)); }
    for (const [k, n] of [...kept]) if (/^ala\d/.test(k) && !want.has(k)) { n.remove(); kept.delete(k); }
  }
  function drawHints() {
    const k = device === 'pad' ? ['Y', 'X', 'RB', 'LB', 'B'] : ['A', 'U', 'D', 'O', 'Esc'], w = [t('ui.h1', 'alarm'), t('ui.h2', 'undo'), t('ui.h3', 'other deck'), t('ui.h4', 'orders and crew'), t('ui.h5', 'back')];
    $('#hints').hidden = device === 'touch' || !deck; html($('#hints'), k.map((x, i) => `<span><kbd>${x}</kbd> ${esc(w[i])}</span>`).join(''));
  }

  function drawPanel() {
    if (open && open.bay && closed(bayOf(open.bay))) open = null;
    if (over()) open = { end: true }; else if (open && open.end) open = null;
    const show = !!open;
    if (show) {
      const id = open.end ? 'end' : open.bay ? 'b' + open.bay : 'c' + open.crew;
      if (panel.dataset.for !== id) { panel.textContent = ''; for (const k of [...kept.keys()]) if (k.startsWith('pn')) kept.delete(k); panel.dataset.for = id; }
      if (open.end) {
        const msg = S.phase === 'won' ? t('ui.won', 'Every order is on its way. Good shift.') : t('ui.lost', 'The shift is over and orders are still waiting.'), again = t('ui.again', 'Start the shift again');
        read(el('pnr', panel, 'h2', 'end'), 'result', esc(msg)); attr(panel, 'aria-label', msg); html(el('pno', panel, 'div', 'sum'), S.orders.map(o => `<div class="${o.sent ? 'ok' : 'soft'}">${cropIcon(o.crop)}<b>${esc(o.to)}</b><span>${o.sent ? svg(ICON.ripe) + ' ' + esc(t('ui.sent', 'Sent')) : esc(t('ui.missed', 'Still waiting'))}</span></div>`).join('')); button(el('pnb', panel, 'button', 'go'), 'restart', esc(again), again);
      } else {
        const b = open.bay && bayOf(open.bay), who = open.crew && S.crew.find(c => c.id === open.crew), title = b ? t('ui.panel', 'Who works in {b}? Two at most.', { b: b.name }) : t('ui.panel2', 'Where should {c} go?', { c: who.name });
        attr(panel, 'aria-label', title); html(el('pnt', panel, 'h2'), esc(title));
        const list = el('pnl', panel, 'div', 'pick');
        if (b) for (const c of S.crew) {
          const here = c.bay === b.id, l = here ? L.rest(c) : L.send(c, b);
          button(el('pn' + c.id, list, 'button'), here ? `assign:${c.id}:rest` : `assign:${c.id}:${b.id}`, `<b>${esc(here ? l : t('ui.send', 'Send {c}', { c: c.name }))}</b> <span class="soft">${svg(ICON[c.bay ? 'person' : 'bed'])} ${esc(c.placeText)}${worn(c) ? ' · ' + esc(t('ui.worn', 'worn out')) : ''}</span>`, l);
        } else {
          if (who.bay) button(el('pnrest', list, 'button'), `assign:${who.id}:rest`, `<b>${svg(ICON.bed)} ${esc(L.rest(who))}</b>`, L.rest(who)); else kept.get('pnrest')?.remove(), kept.delete('pnrest');
          for (const x of S.bays) { const n = el('pn' + x.id, list, 'button'); if (closed(x) || x.id === who.bay) { n.hidden = true; continue; } button(n, `assign:${who.id}:${x.id}`, `<b>${esc(x.name)}</b> <span class="soft">${svg(ICON[ST[x.status]])} ${esc(x.statusText)} · ${svg(ICON.person)} ${x.crew.length}/2</span>`, L.send(who, x)); }
        }
        const e = el('pne', panel, 'div', 'pick'), bk = t('ui.back', 'Back'); button(el('pnbk', e, 'button'), 'back', esc(bk), bk);
        if (b) { const sl = t('ui.seal', 'Seal {b} and lose the crop', { b: b.name }); button(el('pns', e, 'button'), 'seal:' + b.id, svg(ICON.shut) + ' ' + esc(sl), sl); }
      }
    }
    panel.hidden = !show; main.inert = show; if (!show) panel.dataset.for = '';
  }

  function drawToast() {
    if (toast.hidden) return;
    const r = document.activeElement.getBoundingClientRect(), h = toast.offsetHeight, top = pin.getBoundingClientRect().bottom + 6, low = innerHeight - h - 8;
    toast.style.top = (r.bottom > low - 6 && r.top > top + h + 6 ? top : low) + 'px';
  }
  function draw() {
    document.documentElement.style.setProperty('--ts', game.settings.textScale);
    drawPin(); drawTools(); drawBays(); drawCrew(drawOrders()); drawLog(); drawHints(); drawPanel(); if (deck && main.scrollHeight > main.clientHeight + 1) app.classList.add('compact'); keepFocus(); drawToast(); markDeck();
    const fresh = S.alerts.filter(a => a.urgent && !seenAlerts.has(a.id));
    if (fresh.length) { const n = document.createElement('div'); n.textContent = fresh.map(a => a.title + '. ' + a.detail).join(' '); say.replaceChildren(n); }
    seenAlerts = new Set(S.alerts.map(a => a.id));
  }

  // ---- selection ----
  const usable = b => !b.disabled && b.getClientRects().length > 0 && !b.closest('[inert]') && getComputedStyle(b).visibility !== 'hidden';
  const buttons = () => [...document.querySelectorAll('button')].filter(usable), byControl = c => buttons().find(b => b.dataset.control === c);
  const mid = r => [r.left + r.width / 2, r.top + r.height / 2];
  function select(b) { if (!b) return; b.focus({ preventScroll: true }); reveal(b); }
  function reveal(b) { if (!pin.contains(b)) b.scrollIntoView({ block: 'nearest', inline: 'nearest', behavior: 'instant' }); }
  const slotName = b => ['m', 'dn', 'up', 'go'].find(s => b === kept.get('bay' + b.closest('[data-bay]')?.dataset.bay + s));
  // RB: the same button on the other deck, or back to the bays from anywhere else.
  function markDeck() {
    const a = document.activeElement, n = S.bays.length; let b = null;
    const here = a && a.closest('#bays [data-bay]')?.dataset.bay;
    if (here) { const i = S.bays.findIndex(x => x.id === here), s = slotName(a), half = Math.ceil(n / 2); for (const j of [(i + half) % n, (i + half + 1) % n, (i + half - 1) % n]) { b = kept.get('bay' + S.bays[j].id + (s === 'go' ? 'up' : s)); if (b && usable(b)) break; b = null; } }
    else b = (home && usable(home) && home) || buttons().find(x => x.closest('#bays'));
    for (const x of document.querySelectorAll('[data-pad-jump="5"]')) if (x !== b) { attr(x, 'data-pad-jump', null); attr(x, 'data-key-jump', null); }
    if (b) { attr(b, 'data-pad-jump', '5'); attr(b, 'data-key-jump', 'd'); }
  }
  document.addEventListener('focusin', e => {
    const b = e.target; if (b.closest('#bays')) home = b;
    last = { control: b.dataset.control, bay: b.closest('[data-bay]')?.dataset.bay || (b.dataset.control || '').split(':').find(x => bayOf(x)), at: mid(b.getBoundingClientRect()) }; markDeck();
  });
  function keepFocus() {
    const a = document.activeElement;
    // An event may give the lamp a new job. The player keeps the button that was selected.
    if (a === act && !acting && last && last.control && act.dataset.control !== last.control) { const same = byControl(last.control), near = kept.get('bay' + last.bay + 'm'); if (same) return select(same); if (near && usable(near)) return select(near); }
    if (a && a.tagName === 'BUTTON' && usable(a)) { last = { ...last, control: a.dataset.control, at: mid(a.getBoundingClientRect()) }; return; }
    const all = buttons(), near = list => list.map(b => [b, mid(b.getBoundingClientRect())]).sort((p, q) => Math.hypot(p[1][0] - last.at[0], p[1][1] - last.at[1]) - Math.hypot(q[1][0] - last.at[0], q[1][1] - last.at[1]))[0]?.[0];
    if (!panel.hidden) return select(all.find(b => panel.contains(b)));
    const bay = last && last.bay;
    select((last && last.control && all.find(b => b.dataset.control === last.control)) || (bay && near(all.filter(b => b.closest(`[data-bay="${bay}"]`)))) || (last && near(all)) || all.find(b => b.closest('#bays')) || all[0]);
  }
  function move(dx, dy) {
    const cur = document.activeElement, from = cur.getBoundingClientRect(), [cx, cy] = mid(from), inside = !panel.hidden && panel.contains(cur), all = buttons().filter(b => b !== cur && (!inside || panel.contains(b))).map(b => [b, b.getBoundingClientRect()]);
    const side = r => dx ? Math.max(r.top, from.top) - Math.min(r.bottom, from.bottom) : Math.max(r.left, from.left) - Math.min(r.right, from.right);
    let pickd = null, score = Infinity;
    for (const [b, r] of all) {
      const ahead = dx ? (dx > 0 ? r.left - from.right : from.left - r.right) : (dy > 0 ? r.top - from.bottom : from.top - r.bottom); if (ahead < -4) continue;
      const [x, y] = mid(r), gap = Math.max(0, side(r)); if (dx && gap > 4) continue;
      const sc = Math.max(0, ahead) + gap * 3 + (dx ? Math.abs(y - cy) : Math.abs(x - cx)) * 0.2; if (sc < score) { score = sc; pickd = b; }
    }
    // Sideways the rows go round.
    if (!pickd && dx) for (const [b, r] of all) { if (side(r) > -10 || b.parentNode === document.body) continue; const far = dx > 0 ? r.left : -r.right; if (far < score) { score = far; pickd = b; } }
    if (!pickd && dy && inside) for (const [b, r] of all) { const far = (dy > 0 ? r.top : -r.bottom) + Math.abs(mid(r)[0] - cx) * 0.2; if (far < score) { score = far; pickd = b; } }
    if (pickd) select(pickd);
  }
  function jump(sel, lamp) {
    const b = buttons().find(x => x.matches(sel)) || (!panel.hidden && !open.end && [...document.querySelectorAll(sel)][0]); if (!b) return;
    if (open && !panel.contains(b) && !pin.contains(b)) back(); if (lamp && document.activeElement !== act) cameFrom = document.activeElement; if (usable(b)) select(b);
  }

  // ---- actions ----
  const opener = o => o.bay ? kept.get('bay' + o.bay + 'm') : kept.get('crew' + o.crew);
  function back() { if (!open || open.end) return; const o = open; open = null; drawPanel(); select(o.from && usable(o.from) ? o.from : opener(o)); drawToast(); }
  function press(b, control) {
    if (!control) {
      if (!b.dataset.reveals) return; const id = b.closest('[data-bay]')?.dataset.bay; open = id ? { bay: id, from: b === alt ? cameFrom || b : b } : { crew: b.dataset.reveals.split(':')[1], from: b }; drawPanel(); panel.scrollTop = 0;
      const c = id && best(bayOf(id)); select((c && byControl(`assign:${c.id}:${id}`)) || buttons().find(b => panel.contains(b))); return drawToast();
    }
    const [what, x, y] = control.split(':');
    if (what === 'back') return back(); if (what === 'pause') return void game.pause(S.phase !== 'paused'); if (what === 'restart') return void game.restart();
    const lamp = b === act; acting = true;
    const r = { assign: () => game.assign(x, y), 'power-up': () => game.powerUp(x), 'power-down': () => game.powerDown(x), harvest: () => game.harvest(x), repair: () => game.repair(x), seal: () => game.seal(x), ship: () => game.ship(x), undo: () => game.undo() }[what](); acting = false;
    if (!r.ok) { html(toast, esc(r.reason)); toast.hidden = false; toastLeft = 6; return drawToast(); }
    toast.hidden = true;
    if (open && !open.end && (what === 'assign' || what === 'seal')) { back(); const g = what === 'assign' && y !== 'rest' && byControl('repair:' + y); if (g) select(g); }
    // The lamp hands the player back to where they were once the trouble is over.
    if (lamp && !topAlert() && cameFrom && usable(cameFrom)) { select(cameFrom); cameFrom = null; }
    if (what === 'undo' && !S.undo && home && usable(home) && document.activeElement !== home && device !== 'touch') select(home);
  }

  let held = null; // what was pressed is decided when the finger goes down
  const used = d => { if (device !== d) { device = d; drawHints(); } };
  document.addEventListener('pointerdown', e => { used(e.pointerType === 'touch' ? 'touch' : 'key'); const b = e.target.closest('button'); held = b && { b, control: b.dataset.control, x: e.clientX, y: e.clientY }; });
  document.addEventListener('mousedown', e => e.preventDefault());
  document.addEventListener('pointercancel', () => { held = null; });
  document.addEventListener('pointerup', e => { const h = held; held = null; if (!h || Math.hypot(e.clientX - h.x, e.clientY - h.y) > 24) return; if (usable(h.b)) h.b.focus({ preventScroll: true }); press(h.b, h.control); });
  document.addEventListener('click', e => { if (e.detail === 0) { const b = e.target.closest('button'); if (b) press(b, b.dataset.control); } });
  document.addEventListener('keydown', e => {
    if (e.ctrlKey || e.altKey || e.metaKey) return; used('key');
    const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[e.key]; if (d) { e.preventDefault(); return move(...d); }
    if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); const b = document.activeElement; if (!e.repeat && b.tagName === 'BUTTON') press(b, b.dataset.control); return; }
    if (e.key === 'Escape') { e.preventDefault(); return back(); }
    if (!e.repeat && /^[a-z]$/.test(e.key)) jump(`[data-key-jump="${e.key}"]`, e.key === 'a');
  });
  document.addEventListener('keyup', e => { if (e.key === ' ') e.preventDefault(); });

  let was = {}, had = false, nextAt = 0;
  function poll(now) {
    const p = [...navigator.getGamepads()].find(x => x && x.connected);
    if (p) {
      had = true; const on = i => !!(p.buttons[i] && p.buttons[i].pressed), ax = p.axes || [], edge = i => on(i) && !was[i];
      const dir = on(12) || ax[1] < -0.55 ? 'u' : on(13) || ax[1] > 0.55 ? 'd' : on(14) || ax[0] < -0.55 ? 'l' : on(15) || ax[0] > 0.55 ? 'r' : '';
      if (dir || [0, 1, 2, 3, 4, 5, 9].some(on)) used('pad');
      if (dir && (dir !== was.dir || now > nextAt)) { nextAt = now + (dir !== was.dir ? 420 : 140); move(...{ u: [0, -1], d: [0, 1], l: [-1, 0], r: [1, 0] }[dir]); }
      if (edge(0)) press(document.activeElement, document.activeElement.dataset.control); if (edge(1)) back();
      for (const i of [2, 3, 4, 5]) if (edge(i)) jump(`[data-pad-jump="${i}"]`, i === 3); if (edge(9) && !over()) game.pause(S.phase !== 'paused');
      was = { dir }; for (let i = 0; i < 17; i++) was[i] = on(i);
    } else if (had) { had = false; stop(); }
    requestAnimationFrame(poll);
  }
  const stop = () => { if (S.phase === 'running') game.pause(true); };
  addEventListener('gamepaddisconnected', stop); addEventListener('blur', stop); document.addEventListener('visibilitychange', () => { if (document.hidden) stop(); });
  addEventListener('resize', () => { fit(); reserve(); draw(); reveal(document.activeElement); });
  let scale = game.settings.textScale, lastTime = S.timeLeft;
  game.subscribe(s => {
    S = s; if (s.timeLeft !== lastTime && !toast.hidden && --toastLeft <= 0) toast.hidden = true; lastTime = s.timeLeft; draw();
    if (scale !== game.settings.textScale) { scale = game.settings.textScale; reserve(); draw(); drawPin(); reveal(document.activeElement); }
  });
  draw(); reserve(); requestAnimationFrame(poll);
})();
