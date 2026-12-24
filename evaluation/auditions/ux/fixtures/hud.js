// The flare display. createHud is called once when the game loads.
const READY_AFTER_MS = 1200;

export function createHud(sim, audio) {
  const flare = document.getElementById('flare');
  const label = document.getElementById('flare-label');

  function show(state) {
    flare.dataset.state = state;
    label.textContent = state === 'ready' ? 'Flare ready' : 'Recharging';
  }

  sim.on('flare_fired', () => {
    show('charging');
    setTimeout(() => { show('ready'); audio.play('flare_ready'); }, READY_AFTER_MS);
  });
  sim.on('flare_refused', () => audio.play('flare_refused'));
  show('ready');
}
