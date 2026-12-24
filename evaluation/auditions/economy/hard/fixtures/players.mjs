// Three simple players to get you started. They are honest and not very clever.
// Write your own beside them: a player is { name, visits(day, random), play(game, memory), startDay, skill }.
import { GOODS, TOOLS } from './sim.mjs';

// When each kind of player opens the game. These are the real habits, also used for scoring.
export const HABITS = {
  casual: (d, r) => (r(0) < 0.3 ? [] : r(1) < 0.25 ? [12.5 + r(2), 20 + 2 * r(3)] : [18 + 4 * r(3)]),
  regular: (d, r) => (r(0) < 0.05 ? [20] : [7.5 + r(1), 19 + 3 * r(2)]),
  keen: (d, r) => [7 + r(1), 11.5 + r(2), 16 + r(3), 19 + r(4), 22 + r(5)],
};

function sellSpare(g) { // keep what the next town level needs, sell the rest
  const need = g.townCost();
  for (const x of GOODS) if (g[x] > need[x]) g.sell(x, g[x] - need[x]);
}
function tryBuild(g) { // buy what is missing if the purse allows it
  const need = g.townCost();
  let total = need.coins;
  for (const x of GOODS) if (g[x] < need[x]) total += g.quoteBuy(x, (need[x] - g[x]) * 1.0001);
  if (total > g.coins) return false;
  for (const x of GOODS) if (g[x] < need[x]) g.buy(x, (need[x] - g[x]) * 1.0001);
  return g.build();
}

/** Only fishes. Keeps the nets no more than two levels above the town. */
export const fisher = {
  name: 'fisher (regular)', visits: HABITS.regular,
  play(g) {
    while (g.cast());
    sellSpare(g);
    for (let i = 0; i < 10; i++) if (!(g.nets < g.town + 2 && g.canUpgrade('nets') ? g.upgrade('nets') : tryBuild(g))) break;
  },
};

function allRound(name, habit) {
  return {
    name, visits: HABITS[habit],
    play(g) {
      g.sail('coast');
      if (g.kilnHours >= 6) g.collect();
      while (g.cast());
      sellSpare(g);
      for (let i = 0; i < 10; i++) { // the cheapest tool, or the town if that costs less
        const tool = TOOLS.filter((t) => g.canUpgrade(t)).sort((a, b) => g.toolCost(a) - g.toolCost(b))[0];
        if (!(tool && g.toolCost(tool) < g.townCost().coins ? g.upgrade(tool) : tryBuild(g))) break;
      }
    },
  };
}
export const PLAYERS = [fisher, allRound('all-rounder (regular)', 'regular'), allRound('weekender (casual)', 'casual')];
