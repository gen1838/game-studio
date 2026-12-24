// Draft for 1.7. sale.completed gains a field: paid (true or false).
const TAB_LIMIT = 40;
const DAY_TICKS = 480;

// Customers, when a regular buys. tabs is read only here.
export function wantsTab(state, customer, bits) {
  const tab = state.tabs[customer.name];
  const owed = tab ? tab.reduce((sum, t) => sum + t.bits, 0) : 0;
  return customer.regular && owed + bits <= TAB_LIMIT;
}

// Wallet
on('sale.completed', (state, e) => {
  if (e.paid) state.wallet.bits += e.bits;
});

// Ledger
on('sale.completed', (state, e) => {
  if (e.paid) state.today.takingsBits += e.bits;
});

// Tabs
on('sale.completed', (state, e) => {
  if (e.paid) return;
  const tab = (state.tabs[e.customerName] ??= []);
  tab.push({ saleId: e.saleId, bits: e.bits, dueTick: state.clock.tick + 3 * DAY_TICKS });
});

on('day.closed', (state, e) => {
  for (const name of Object.keys(state.tabs)) {
    const due = state.tabs[name].filter((t) => t.dueTick <= state.clock.tick);
    for (const t of due) state.wallet.bits += t.bits;
    state.tabs[name] = state.tabs[name].filter((t) => !due.includes(t));
  }
});

// Save upgrade
export function upgradeToV8(save) {
  // slot1.bak still holds the version 7 save, so going back to 1.6 is safe.
  return { ...save, version: 8, tabs: {} };
}
