// Lantern Run 2.3 save module
export const KEY = 'lantern-run-save';

const blank = () => ({ v: 2, cleared: [], best: {}, music: 0.8, reduceFlashes: false });

export function load(storage) {
  let data;
  try {
    data = JSON.parse(storage.getItem(KEY));
  } catch {
    data = null;
  }
  if (data?.v === 1) {
    const best = {};
    for (const [id, ticks] of Object.entries(data.best)) best[id] = ticks * 2;
    data = { ...blank(), cleared: data.cleared, best };
  }
  if (data?.v !== 2) data = blank();
  storage.setItem(KEY, JSON.stringify(data));
  return data;
}

export function record(storage, save, levelId, ticks) {
  if (!save.cleared.includes(levelId)) save.cleared.push(levelId);
  const old = save.best[levelId];
  if (!old || ticks < old) save.best[levelId] = ticks;
  storage.setItem(KEY, JSON.stringify(save));
  return save;
}
