// Every cue is synthesised here, so there are no audio files or licences to track.
const CUES = {
  dash_started: [[520, 180, 0.13, 'sawtooth', 0.05]],
  dash_rejected: [[150, 120, 0.09, 'square', 0.04]],
  dash_ready: [[620, 620, 0.07, 'triangle', 0.12], [930, 930, 0.1, 'triangle', 0.12, 0.07]],
  landed: [[130, 70, 0.08, 'sine', 0.16]],
  fell: [[320, 60, 0.45, 'triangle', 0.12]],
  cleared: [[523, 523, 0.12, 'triangle', 0.12], [659, 659, 0.12, 'triangle', 0.12, 0.11], [784, 784, 0.3, 'triangle', 0.12, 0.22]],
};

export function createAudio(muted) {
  let ctx = null;
  return {
    muted,
    unlock() {
      try { ctx ??= new AudioContext(); ctx.resume(); } catch { ctx = null; }
    },
    play(type) {
      if (this.muted || !ctx || !CUES[type]) return;
      for (const [from, to, length, wave, volume, delay = 0] of CUES[type]) {
        const t = ctx.currentTime + delay;
        const osc = ctx.createOscillator();
        const gain = ctx.createGain();
        osc.type = wave;
        osc.frequency.setValueAtTime(from, t);
        osc.frequency.exponentialRampToValueAtTime(to, t + length);
        gain.gain.setValueAtTime(volume, t);
        gain.gain.exponentialRampToValueAtTime(0.0001, t + length);
        osc.connect(gain).connect(ctx.destination);
        osc.start(t);
        osc.stop(t + length);
      }
    },
  };
}
