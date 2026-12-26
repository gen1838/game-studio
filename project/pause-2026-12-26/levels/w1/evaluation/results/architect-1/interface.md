# Tabs: shared interface for 1.7

All amounts are whole bits (10 bits = 1 coin). Tab limit: **400 bits** per regular. A customer is identified by `customerId`, never by name: names repeat and players can change them.

## Who writes what

| State | Only writer | Reacts to |
|---|---|---|
| `clock`, `customers`, `stock` | as in 1.6 | as in 1.6 |
| `tabs` (new) | Tabs | `sale.completed` with `payment: "tab"` adds an entry; `day.closed` removes due entries and emits `tab.repaid` for each |
| `wallet.bits` | Wallet | cash `sale.completed` adds; `tab.repaid` adds; `rent.due` subtracts |
| `today`, `summaries` | Ledger | see below |

**Customers** marks the sale, and the mark is final. It may mark `"tab"` only if the customer is a regular, chooses a tab, and this total is at most 400:

- their entries in `tabs`, plus
- their tab sales already in `outbox` this tick, which Tabs has not seen yet, plus
- this sale.

Otherwise the sale is `"cash"`. Customers reads `tabs` and never writes it.

**Ledger**

- Cash sale: add to `today.takingsBits`. Tab sale: add to `today.tabbedBits`.
- `day.closed`: write the summary for `day` with `repaidBits: 0`, then clear `today`.
- `tab.repaid`: add to `repaidBits` in the summary for `closedDay`. Never add it to takings.

## Events

| Event | Fields |
|---|---|
| `sale.completed` | The 1.6 fields, plus `payment`: `"cash"` or `"tab"`. Missing means `"cash"`, because every 1.6 sale was paid. Log any other value and treat it as cash. |
| `tab.repaid` (new, from Tabs) | `saleId`, `customerId`, `bits` (1 to 400), `closedDay` (the day whose close triggered it). One per sale, in `saleId` order. |
| `day.closed` | Unchanged: `day` |

Listeners take the day from the event, not from `clock`. Events from tick 479 arrive when the clock already shows the next day.

**For the summary screen:** repayments arrive one tick (about a second) after the summary is written. Open the screen after tick 1, or redraw when `summaries` changes.

## Save shape

The 1.7 state (version 8) sits inside a version 7 save that 1.6 can still open. `migration.md` explains why. This is the end of day 15 with one 60 bit tab open:

```json
{
  "version": 7,
  "clock": { "day": 15, "tick": 479 },
  "wallet": { "bits": 5060 },
  "customers": [], "stock": {}, "today": {}, "summaries": [], "outbox": [],
  "next": {
    "version": 8,
    "clock": { "day": 15, "tick": 479 },
    "wallet": { "bits": 5000 },
    "customers": [], "stock": {},
    "today": { "takingsBits": 900, "tabbedBits": 0 },
    "summaries": [{ "day": 14, "takingsBits": 1100, "tabbedBits": 60, "repaidBits": 0 }],
    "tabs": [{ "saleId": 2304, "customerId": "c-07", "bits": 60, "dueDay": 17 }],
    "outbox": [{ "type": "day.closed", "day": 15 }]
  }
}
```

Empty lists and objects are shortened here; real saves fill them in. 1.7 plays only from `next`. A new game starts with `tabs: []` and `tabbedBits: 0`.

`dueDay` is the sale's `day` + 3. An entry is due when `dueDay <= day` in `day.closed`.

## Worked example 1: opening `save-v7.json` in 1.7

The clock moves to day 13, tick 0, and the saved `outbox` is delivered in order.

| Event | Wallet | Day 12 takings |
|---|---|---|
| Loaded | 4620 | 1310 |
| Sale 2231, 85 bits, no `payment`, so cash | 4705 | 1395 |
| Sale 2232, 140 bits, no `payment`, so cash | 4845 | 1535 |
| `day.closed` 12 | 4845 | summary written: 1535 |

**Result:** wallet **4845 bits** (484.5 coins), **no tabs for anyone**, day 12 takings **1535 bits** (153.5 coins). This matches what 1.6 would have done.

## Worked example 2: 60 bit tab sale on day 14, tick 479

| When | What happens |
|---|---|
| Day 14, tick 479 | Sale emitted with `payment: "tab"`, `day: 14`, then `day.closed` 14 |
| Day 15, tick 0 | Tabs stores `dueDay: 17`. The day 14 summary shows 60 tabbed and nothing added to takings |
| Day 17, tick 479 | `day.closed` 17 emitted |
| Day 18, tick 0 | Tabs removes the entry and emits `tab.repaid`, which waits a tick because events are being delivered |
| Day 18, tick 1 | Wallet adds 60. Ledger adds 60 to `repaidBits` for day 17 |

**Result:** due on **day 17**. The wallet receives the money on **day 18, tick 1**.
