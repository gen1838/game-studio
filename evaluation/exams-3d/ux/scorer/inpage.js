// Runs inside the page before anything else. The page's clock only moves when the scorer moves it.
(() => {
  let now = 1000, id = 1;
  const jobs = new Map(), frames = new Map(), realRaf = window.requestAnimationFrame.bind(window);
  const START = 1.75e12;
  performance.now = () => now;
  Date.now = () => START + now;
  const add = (fn, ms, every) => { const n = id++; jobs.set(n, { fn, at: now + Math.max(1, ms || 0), every }); return n; };
  window.setTimeout = (fn, ms, ...a) => add(() => (typeof fn === 'function' ? fn(...a) : 0), ms);
  window.setInterval = (fn, ms, ...a) => add(() => fn(...a), ms, Math.max(4, ms || 0));
  window.clearTimeout = window.clearInterval = (n) => jobs.delete(n);
  window.requestAnimationFrame = (fn) => { const n = id++; frames.set(n, fn); return n; };
  window.cancelAnimationFrame = (n) => frames.delete(n);
  const pads = { on: false, buttons: Array.from({ length: 17 }, () => ({ pressed: false, touched: false, value: 0 })), axes: [0, 0, 0, 0] };
  navigator.getGamepads = () => (pads.on ? [{ connected: true, index: 0, id: 'Standard pad', mapping: 'standard', buttons: pads.buttons, axes: pads.axes, timestamp: now }] : []);
  const known = new WeakMap();
  function advance(ms) {
    now += ms;
    for (const [n, j] of [...jobs]) if (j.at <= now) { if (j.every) j.at = now + j.every; else jobs.delete(n); try { j.fn(); } catch (e) { exam.errors.push(String(e)); } }
    const list = [...frames.values()]; frames.clear();
    for (const f of list) try { f(now); } catch (e) { exam.errors.push(String(e)); }
    for (const a of document.getAnimations()) {
      if (!known.has(a)) { known.set(a, 0); a.pause(); }
      const t = known.get(a) + ms * (a.playbackRate || 1), end = a.effect?.getComputedTiming().endTime ?? 0;
      known.set(a, t);
      if (Number.isFinite(end) && t >= end) { try { a.finish(); } catch { a.cancel(); } } else a.currentTime = t;
    }
  }
  const box = (r) => ({ x: r.left, y: r.top, w: r.width, h: r.height, cx: r.left + r.width / 2, cy: r.top + r.height / 2 });
  const shown = (el) => el.checkVisibility({ opacityProperty: true, visibilityProperty: true });
  const exam = window.exam = {
    errors: [], pads,
    waiting: () => jobs.size + frames.size > 0,
    /** Before the game has started the clock moves only for an interface that waits for it. */
    wake() { advance(1000 / 30); },
    /** All interfaces start their flight at the same moment of the page's clock. */
    line(ms) { while (now < ms) advance(1000 / 30); },
    /** Two real frames: by then styles are worked out and pictures they need have been asked for. */
    painted: () => new Promise((ok) => realRaf(() => realRaf(() => ok()))),
    /** Moves the time of the game and all that is dated by it. */
    pass(dt) {
      const s = kitewake.game.state;
      if (s.paused) return;
      s.t += dt;
      for (const c of s.captions) c.until += dt;
      for (const k of s.kites) k.lastSeen.t += dt;
    },
    // Lets time pass while every kite stays where it is.
    settle(seconds) { const n = Math.round(seconds * 30); for (let i = 0; i < n; i++) { exam.pass(1 / 30); kitewake.ui.update(1 / 30); advance(1000 / 30); } },
    live(seconds) { const n = Math.round(seconds * 30); for (let i = 0; i < n; i++) { kitewake.step(1); advance(1000 / 30); } },
    /** A place `off` radians away from the middle of the view, on the side `turn` (0 right, 90 up). */
    at(turn, off, dist) {
      const m = kitewake.view.camera.matrixWorld.elements, a = Math.sin(off) * Math.cos(turn), b = Math.sin(off) * Math.sin(turn), c = -Math.cos(off);
      return [0, 1, 2].map((i) => m[12 + i] + dist * (m[i] * a + m[4 + i] * b + m[8 + i] * c));
    },
    screen(p) {
      const cam = kitewake.view.camera, { width, height } = kitewake.view, v = cam.matrixWorldInverse.elements, q = cam.projectionMatrix.elements;
      const e = [0, 1, 2].map((i) => v[i] * p[0] + v[4 + i] * p[1] + v[8 + i] * p[2] + v[12 + i]);
      return { x: (1 + (q[0] * e[0]) / -e[2]) * width / 2, y: (1 - (q[5] * e[1]) / -e[2]) * height / 2, r: Math.max(9, (5 * q[5] * height) / 2 / -e[2]), ahead: e[2] < 0 };
    },
    /** Leaves only the 3D picture, wherever in the page the interface lives. */
    hide(on) {
      let s = document.getElementById('exam-hide');
      if (!on) { s?.remove(); return exam.settle(1); }
      s = document.createElement('style'); s.id = 'exam-hide';
      s.textContent = 'html > :not(head, body), body > :not(#view), html::before, html::after, body::before, body::after { display: none !important } #view { filter: none !important; opacity: 1 !important; transform: none !important; clip-path: none !important; mask: none !important }';
      document.head.append(s);
    },
    clearText(on) {
      let s = document.getElementById('exam-clear');
      if (!on) return s?.remove();
      s = document.createElement('style'); s.id = 'exam-clear';
      s.textContent = '*{-webkit-text-fill-color:transparent!important;transition:none!important} text,tspan{fill:transparent!important}';
      document.head.append(s);
    },
    /** Every visible line of real text, with its size on the glass. */
    text() {
      const out = [], walk = document.createTreeWalker(document.getElementById('ui'), NodeFilter.SHOW_TEXT);
      for (let n; (n = walk.nextNode());) {
        const el = n.parentElement, words = n.data.replace(/\s+/g, ' ');
        if (!words.trim() || ['STYLE', 'SCRIPT', 'TITLE', 'DESC'].includes(el.tagName.toUpperCase()) || !shown(el)) continue;
        const range = document.createRange(); range.selectNodeContents(n);
        const lines = [...range.getClientRects()].filter((r) => r.width > 1 && r.height > 1).map(box);
        if (!lines.length) continue;
        let k = 1;
        if (el.ownerSVGElement) { const m = el.getScreenCTM(); k = Math.hypot(m.c, m.d); }
        else { let h = el; while (h && !h.offsetHeight) h = h.parentElement; if (h) k = h.getBoundingClientRect().height / h.offsetHeight; }
        let cut = false;
        for (let p = el; p && p.id !== 'ui'; p = p.parentElement) {
          const s = getComputedStyle(p);
          if (s.overflowX === 'visible' && s.overflowY === 'visible') continue;
          const b = p.getBoundingClientRect();
          if (lines.some((r) => r.x < b.left - 2 || r.y < b.top - r.h * 0.2 || r.x + r.w > b.right + 2 || r.y + r.h > b.bottom + r.h * 0.2)) cut = true;
          if (s.textOverflow === 'ellipsis' && p.scrollWidth > p.clientWidth + 1) cut = true;
        }
        out.push({ words, size: parseFloat(getComputedStyle(el).fontSize) * k, lines, cut, menuPart: !!el.closest('[data-setting],[data-rebind],[data-close]'), act: el.closest('[data-act]')?.dataset.act ?? null });
      }
      return out;
    },
    controls() { return [...document.querySelectorAll('[data-act]')].filter(shown).map((el) => ({ act: el.dataset.act, ...box(el.getBoundingClientRect()) })).filter((c) => c.w > 0); },
    hit(x, y, sel) { return document.elementFromPoint(x, y)?.closest(sel)?.matches(sel) ? document.elementFromPoint(x, y).closest(sel) : null; },
    find(sel) {
      const el = [...document.querySelectorAll(sel)].find(shown);
      if (!el) return null;
      return { ...box(el.getBoundingClientRect()), focused: el === document.activeElement || el.contains(document.activeElement) };
    },
    focus() { const el = document.activeElement; return !el || el === document.body ? null : { ...box(el.getBoundingClientRect()), tag: JSON.stringify(el.dataset) }; },
  };
})();
