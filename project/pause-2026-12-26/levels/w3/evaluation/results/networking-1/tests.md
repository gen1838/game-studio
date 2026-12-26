# Tests for protocol version 2

All NOT_RUN: no code has been run.

**Start of every test:** Ada, Bea, Cy and Dov have gold 500, held 0. Lot 7 opens at 60.000, price 50, `closesAt` 80.000, and closes then. Times are at the server. `B1 +20 (80)` means `cmdId` B1, `by` 20, `seenPrice` 80. The same name is the same id. Owner decisions are "no" except in test 6.

**After every step:** gold + held + paid = 2,000. **At every end:** all held is 0.

## 1. Ack lost twice, last resend in the next lot

1. 62.100 Ada `A1 +30 (50)`: price 80.
2. 66.600 Bea on b1 `B1 +20 (80)`: price 100, Bea 400 / held 100. **Ack and events to Bea lost**, b1 drops.
3. 71.200 Bea opens b2. Snapshot: price 100, leader Bea, 400 / 100, `closesAt` 80.000.
4. 71.300 `B1` again: accepted from memory, no event. **Ack lost**, b2 drops.
5. 80.000 Lot 7 closes. 90.000 Lot 8 opens at price 40.
6. 100.000 Bea opens b3. 100.100 `B1` again, 33.5 s after the first: **accepted**, not `closed`.

**End:** lot 7 price 100, winner Bea. Lot 8 price 40, no leader. Ada 500, **Bea 400**, Cy 500, Dov 500.

## 2. The raise itself is lost

1. 62.100 Ada `A1 +30 (50)`: price 80.
2. Bea sends `B1 +20 (80)` on b1. **It never arrives**, and b1 drops.
3. 71.200 Bea opens b2. Snapshot: price 80, leader Ada, Bea 500 / 0.
4. 71.300 `B1` again: accepted for the first time, price 100.
5. 74.300 `B1` again: same ack, no event.

**End:** price 100, winner Bea. Ada 500, **Bea 400**, Cy 500, Dov 500.

## 3. A leader raises again on purpose, up to their last gold

Lot 7 opens at price **440**.

1. 62.000 Bea `B1 +30 (440)`: price 470, Bea 30 / 470.
2. 63.000 Bea `B2 +30 (470)`: accepted, since 30 + 470 covers 500. Bea 0 / 500.
3. 64.000 Bea `B3 +20 (500)`: rejected `cannot_afford`.

**End:** price 500, winner Bea. Ada 500, **Bea 0**, Cy 500, Dov 500.

## 4. The old connection is still open and its copy arrives late

1. Bea sends `B1 +20 (50)` on b1. **It is delayed.**
2. 64.000 Bea opens b2. Snapshot: price 50, no leader. b1 is `replaced`.
3. 64.100 `B1` on b2: accepted, price 70, Bea 430 / 70.
4. 64.500 The delayed `B1` arrives on b1: ignored, no ack.
5. 66.000 The server notices b1's close: Bea stays connected.
6. 68.000 Ada `A1 +30 (70)`: price 100, Ada 400 / 100. Bea gets the price and 500 / 0 **on b2**.
7. 69.000 `B1` again on b2: accepted from memory. Ada still leads at 100.

**End:** price 100, winner Ada. **Ada 400**, Bea 500, Cy 500, Dov 500.

## 5. Raises around the close, with a claimed time left

Dov is 0.320 s away. Send raises directly, not through the button.

1. 62.100 Ada `A1 +30 (50)`: price 80.
2. 79.920 Dov `D1 +20 (80)`, sent 79.600: accepted, price 100, Dov 400 / 100.
3. 80.000 exactly, **before the close timer fires**, Ada `A2 +30 (100)`: rejected `closed`. Then the lot closes.
4. 80.120 Dov `D2 +20 (100)`, sent 79.800, with an extra `timeLeft: 200`: rejected `closed`. **Ack lost.**
5. 82.800 Dov's client resends `D2`, arriving 83.120: `closed` from memory.

**End:** price 100, winner Dov. Ada 500, Bea 500, Cy 500, **Dov 400**.

If decision 2 is yes, Dov's countdown must also read 19.68 when `lot.opened` arrives at 60.320.

## 6. The price moves between tap and server

Run once for each answer to decision 1.

1. 62.100 Ada `A1 +30 (50)`: price 80.
2. 64.000 Cy `C1 +20 (80)`: price 100.
3. 66.450 Ada `A2 +30 (100)`: price 130.
4. 66.520 Bea `B1 +20 (100)`, sent 66.400 from a button reading "Raise to 120".

| Decision 1 | `B1` | Price | Winner | Ada | Bea | Cy | Dov |
|---|---|---|---|---|---|---|---|
| No | accepted | 150 | Bea | 500 | **350** | 500 | 500 |
| Yes | rejected `price_moved` | 130 | Ada | **370** | 500 | 500 | 500 |
