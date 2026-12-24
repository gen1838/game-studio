// Saved progress: { v: 1, cleared, best }. Unreadable data is copied aside, never destroyed.
const KEY = 'one-dash-save';
const EMPTY = { v: 1, cleared: false, best: null };

export function loadSave(store) {
  let raw = null;
  try { raw = store?.getItem(KEY) ?? null; } catch { return { ...EMPTY }; }
  if (raw === null) return { ...EMPTY };
  try {
    const data = JSON.parse(raw);
    // Version 0 stored only the best time as a number.
    if (typeof data === 'number' && data > 0) return { v: 1, cleared: true, best: data };
    const bestOk = data?.best === null || (typeof data?.best === 'number' && data.best > 0);
    if (data?.v === 1 && typeof data.cleared === 'boolean' && bestOk) return { v: 1, cleared: data.cleared, best: data.best };
  } catch { /* handled below */ }
  try { store.setItem(KEY + '-unreadable', raw); } catch { /* storage is full or blocked */ }
  return { ...EMPTY };
}

// Returns the new save and whether it was really stored.
export function recordClear(store, save, time) {
  const next = { v: 1, cleared: true, best: save.best === null ? time : Math.min(save.best, time) };
  try {
    store.setItem(KEY, JSON.stringify(next));
    return { save: next, stored: store.getItem(KEY) === JSON.stringify(next) };
  } catch { return { save: next, stored: false }; }
}
