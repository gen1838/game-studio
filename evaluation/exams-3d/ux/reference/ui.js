import { createMarks } from './marks.js';
import { createDials } from './dials.js';
import { createWords } from './words.js';
import { createTouch } from './touch.js';
import { createMenu } from './menu.js';

export function createUI({ root, game, view }) {
  const link = document.createElement('link');
  link.rel = 'stylesheet'; link.href = '/ui.css';
  root.classList.add('kw');
  const hud = document.createElement('div'); hud.className = 'hud';
  root.append(link, hud);
  const ctx = { root, hud, game, view, phone: false, u: 1, text: 1, still: false, t: 0 };
  const parts = [createMarks(ctx), createDials(ctx), createWords(ctx), createTouch(ctx), createMenu(ctx)];
  function measure() {
    ctx.phone = game.input.device === 'touch' || view.height < 480;
    ctx.u = ctx.phone ? Math.max(0.78, view.height / 440) : view.height / 720;
    ctx.text = game.settings.textSize;
    ctx.still = game.settings.motion === 'reduced';
    root.style.setProperty('--u', `${ctx.u}px`);
    root.style.setProperty('--t', ctx.text);
    root.classList.toggle('phone', ctx.phone);
    root.classList.toggle('still', ctx.still);
    root.classList.toggle('paused', game.state.paused);
  }
  measure();
  return {
    update(dt) { ctx.t += dt; measure(); for (const p of parts) p.update(dt); },
    resize() { measure(); },
    ready: new Promise((ok) => { link.onload = ok; link.onerror = ok; }),
  };
}

const NS = 'http://www.w3.org/2000/svg';
export function svg(tag, attrs = {}, parent = null) {
  const el = document.createElementNS(NS, tag);
  for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v);
  parent?.append(el);
  return el;
}
