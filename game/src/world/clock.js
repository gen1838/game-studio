// Converts frame times into whole simulation ticks, so 30, 60 and 144 FPS play the same.
export function createClock(ticksPerSecond) {
  const tickMs = 1000 / ticksPerSecond;
  let carry = 0;
  return {
    ticksFor(frameMs) {
      carry += Math.min(frameMs, 100);
      const ticks = Math.floor(carry / tickMs + 1e-6);
      carry = Math.max(0, carry - ticks * tickMs);
      return ticks;
    },
    reset() { carry = 0; },
  };
}
