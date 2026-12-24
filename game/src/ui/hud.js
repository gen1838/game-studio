// Interface. It reads the simulation's own cooldown and keeps no timer.
const $ = (id) => document.getElementById(id);
const COPY = {
  title: { title: 'One Dash', text: 'Reach the door.', main: 'Play' },
  paused: { title: 'Paused', text: 'The dash waits with you.', main: 'Resume' },
  fallen: { title: 'You fell', text: 'Back to the start, and try again.', main: 'Try again' },
  cleared: { title: 'You made it', text: '', main: 'Play again' },
};
const seconds = (t) => t.toFixed(2) + ' s';

export function createHud(rules, actions) {
  let shownPhase = null, shownReady = null;
  $('main').onclick = actions.main;
  $('again').onclick = actions.restart;
  $('sound').onclick = actions.mute;
  $('pause').onclick = actions.pause;

  function setMuted(muted) {
    $('sound').textContent = muted ? 'Turn sound on' : 'Turn sound off';
  }

  function render(sim, save, stored, device) {
    const left = sim.dash.cooldownTicks, ready = left === 0;
    if (ready !== shownReady) {
      shownReady = ready;
      $('dash').dataset.ready = ready;
      $('dash-label').textContent = ready ? 'Dash ready' : 'Recharging';
    }
    $('fill').style.strokeDashoffset = ready ? 0 : 100 * (left / rules.dash.cooldown_ticks);
    document.body.dataset.device = device;
    if (sim.phase === shownPhase) return;
    shownPhase = sim.phase;
    document.body.dataset.phase = sim.phase;
    const copy = COPY[sim.phase];
    $('menu').hidden = !copy;
    if (!copy) { document.activeElement?.blur?.(); return; }
    $('heading').textContent = copy.title;
    $('main').textContent = copy.main;
    $('again').hidden = sim.phase !== 'paused';
    $('controls').hidden = sim.phase === 'cleared' || sim.phase === 'fallen';
    let text = copy.text;
    if (sim.phase === 'cleared') {
      text = `${seconds(sim.time())} on attempt ${sim.attempt}. Best time ${seconds(save.best)}.`;
      if (!stored) text += ' This browser would not save it.';
    }
    if (sim.phase === 'title' && save.cleared) text += ` Best time ${seconds(save.best)}.`;
    $('text').textContent = text;
    $('main').focus({ preventScroll: true });
  }
  return { render, setMuted };
}
