# How the live game works (1.6)

## Time

- One tick is one minute of market time. A day has 480 ticks, numbered 0 to 479.
- `clock.day` goes up by one and `clock.tick` returns to 0 after tick 479.

## Money

- All amounts in state, events and saves are whole numbers of bits. 10 bits make 1 coin.
- Players and design documents talk in coins. The screen divides by 10.

## Events

- A system never calls another system. It emits an event.
- Events emitted during a tick go into `outbox`. They are delivered at the start of the next tick, in the order they were emitted. An event emitted while others are being delivered waits for the tick after that.
- Clock emits `day.closed { day }` as the last event of tick 479.
- The autosave is written at the end of tick 479, after that event is emitted. `outbox` is part of the save. After loading, the next tick delivers it as usual.

## Who writes what

| State | Only writer | Reacts to |
|---|---|---|
| `clock` | Clock | each tick |
| `customers` | Customers | each tick |
| `stock` | Stock | `sale.completed` |
| `wallet.bits` | Wallet | `sale.completed` adds `bits`; `rent.due` subtracts `bits` |
| `today`, `summaries` | Ledger | `sale.completed` adds to `today.takingsBits`; `day.closed` writes the summary for `day` and clears `today` |

`sale.completed` carries `saleId`, `customerId`, `customerName`, `item`, `bits`, `day` and `tick`. Every sale in 1.6 is paid on the spot.
Players can rename a regular from the notebook screen.
