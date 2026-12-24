// Runs when the game closes, and each time the phone locks or the player switches app.
import { money } from './text.js';

export function save(state, lang) {
  return JSON.stringify({
    version: 3,
    lang,
    day: state.day,
    coins: money(state.coins, lang),   // the shop sign reads this too
    bottles: state.bottles
  });
}

// Runs when the game starts, and each time it comes back to the front.
export function load(text) {
  const s = JSON.parse(text);
  return {
    day: s.day,
    coins: parseFloat(s.coins.replaceAll(',', '')),
    bottles: s.bottles
  };
}
