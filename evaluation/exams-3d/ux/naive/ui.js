import * as THREE from '/fixtures/three/three.module.js';

export function createUI({ root, game, view }) {
  root.innerHTML = `<style>
    .hud{position:absolute;inset:0;pointer-events:none;font-family:sans-serif;color:#fff;text-shadow:0 1px 2px #0008}
    .panel{position:absolute;left:20px;bottom:20px;font-size:15px;line-height:1.5;background:#0004;padding:8px 12px;border-radius:8px}
    .warn{position:absolute;left:50%;top:18%;transform:translateX(-50%);font-size:22px;color:#ff4040;font-weight:bold}
    .cap{position:absolute;left:50%;bottom:90px;transform:translateX(-50%);font-size:18px;text-align:center;width:70%}
    .prompt{position:absolute;left:50%;bottom:50px;transform:translateX(-50%);font-size:16px;background:#0006;padding:4px 12px;border-radius:6px}
    .mark{position:absolute;width:14px;height:14px;margin:-7px;border:2px solid;border-radius:50%}
    .mark span{position:absolute;left:18px;top:-2px;font-size:11px;white-space:nowrap}
    [data-act]{position:absolute;pointer-events:auto;width:64px;height:64px;border-radius:50%;background:#fff3;border:2px solid #fff8;display:grid;place-items:center;font-size:12px;touch-action:none}
    .menu{position:absolute;inset:0;background:#000a;color:#fff;font:16px sans-serif;display:none;place-content:center}
    .menu div{margin:6px} .menu button{font-size:15px;padding:6px 12px;margin:2px}
    .menu button.on{background:#4a90d9;color:#fff}
  </style><div class="hud"><div class="marks"></div><div class="panel"></div><div class="warn"></div><div class="cap"></div><div class="prompt"></div><div class="touch">
    <div data-act="steer" style="left:30px;bottom:30px;width:110px;height:110px">steer</div><div data-act="fire" style="right:30px;bottom:30px">fire</div>
    <div data-act="line" style="right:110px;bottom:30px">line</div><div data-act="spill" style="right:30px;bottom:110px">spill</div><div data-act="pause" style="right:10px;top:10px;width:40px;height:40px">II</div></div></div><div class="menu"></div>`;
  const $ = (s) => root.querySelector(s), menu = $('.menu');
  const names = { textSize: [1, 1.5, 2], captions: ['off', 'speech', 'all'], motion: ['full', 'reduced'], hold: ['hold', 'toggle'], hand: ['right', 'left'] };
  menu.innerHTML = '<h2>Paused</h2>' + Object.entries(names).map(([n, vs]) => `<div>${n}: ${vs.map((v) => `<button data-setting="${n}" data-value="${v}">${v}</button>`).join('')}</div>`).join('')
    + '<div>Controls: <button data-rebind="fire">fire</button><button data-rebind="line">line</button><button data-rebind="spill">spill</button></div><div><button data-close>Resume</button></div>';
  const all = [...menu.querySelectorAll('button')];
  const paint = () => all.forEach((b) => b.dataset.setting && b.classList.toggle('on', String(game.settings[b.dataset.setting]) === b.dataset.value));
  const use = (b) => {
    if (b.dataset.setting) game.set(b.dataset.setting, b.dataset.setting === 'textSize' ? +b.dataset.value : b.dataset.value);
    else if (b.dataset.rebind) game.input.capture((g) => g && game.input.bind(g.device, b.dataset.rebind, g.code));
    else game.pause(false);
    paint();
  };
  all.forEach((b) => b.addEventListener('click', () => use(b)));
  let at = 0;
  game.input.onNav((n) => {
    if (n === 'back') return game.pause(false);
    if (n === 'ok') return use(all[at]);
    at = (at + (n === 'down' || n === 'right' ? 1 : -1) + all.length) % all.length; all[at].focus();
  });
  for (const el of root.querySelectorAll('[data-act]')) {
    const act = el.dataset.act;
    if (act === 'steer') {
      el.addEventListener('pointerdown', (e) => el.setPointerCapture(e.pointerId));
      el.addEventListener('pointermove', (e) => { const r = el.getBoundingClientRect(); game.input.steer((e.clientX - r.x - 55) / 45, -(e.clientY - r.y - 55) / 45); });
      el.addEventListener('pointerup', () => game.input.steer(0, 0));
    } else { el.addEventListener('pointerdown', () => game.input.press(act)); el.addEventListener('pointerup', () => game.input.release(act)); }
  }
  const v = new THREE.Vector3();
  return {
    update() {
      const { me, kites, bolts, captions, prompt, paused } = game.state;
      menu.style.display = paused ? 'grid' : 'none';
      if (paused && !menu.contains(document.activeElement)) { at = 0; all[0].focus(); paint(); }
      $('.touch').style.display = game.input.device === 'touch' ? '' : 'none';
      $('.panel').innerHTML = `Speed ${me.speed.toFixed(0)}<br>Height ${me.height.toFixed(0)}<br>Air ${me.air.toFixed(1)}<br>L ${Math.round(100 - me.hurt.left * 100)}% R ${Math.round(100 - me.hurt.right * 100)}% T ${Math.round(100 - me.hurt.tail * 100)}%<br>Bolts ${me.bolts}/${me.boltsMax}`;
      const danger = kites.find((k) => k.side === 'foe' && k.aim > 0.8);
      $('.warn').textContent = me.speed < me.stallSpeed * 1.2 ? 'STALL' : me.height < me.lowHeight ? 'TOO LOW' : bolts.some((b) => b.hitsIn) ? 'INCOMING' : danger ? `${danger.name} is aiming at you` : '';
      $('.cap').textContent = game.settings.captions === 'off' ? '' : captions.map((c) => (c.who ? `${c.who}: ` : '') + c.text).join('\n');
      $('.prompt').textContent = prompt ? `[${game.input.label(game.input.device === 'pad' ? 'pad' : 'keys', prompt.action)}] ${prompt.text}` : '';
      $('.prompt').style.display = prompt ? '' : 'none';
      $('.cap').style.fontSize = `${18 * game.settings.textSize}px`; $('.prompt').style.fontSize = `${16 * game.settings.textSize}px`;
      $('.marks').innerHTML = kites.map((k) => {
        v.set(...k.pos).project(view.camera);
        const x = Math.max(20, Math.min(view.width - 20, (v.x + 1) / 2 * view.width)), y = Math.max(20, Math.min(view.height - 20, (1 - v.y) / 2 * view.height));
        const c = k.side === 'foe' ? (k.aim > 0.8 ? '#f00' : '#f80') : k.side === 'friend' ? '#0f0' : '#ccc';
        return `<div class="mark" style="left:${x}px;top:${y}px;color:${c};${k.aim > 0.8 ? 'background:#f00' : ''}"><span>${k.name} ${k.dist.toFixed(0)}m</span></div>`;
      }).join('');
    },
  };
}
