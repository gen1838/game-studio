# Lot 7, playtest 14: what happened

Bea tapped once and was charged as if she had raised twice. A separate gold bug then destroyed 150 of her gold. Dov's raise was late, but his countdown told him it was not. Times are server seconds.

## Gold at the close

| Player | Start | End gold | End held |
|---|---|---|---|
| Ada | 500 | 500 | 0 |
| Bea | 500 | **180** | 0 |
| Cy | 500 | 500 | 0 |
| Dov | 500 | 500 (no gold event was sent to him) | 0 |
| **Total** | **2,000** | **1,680** | **0** |

Of the missing 320, **170 was paid for the lot** and **150 vanished**. Gold may only leave as payment, so the 150 is a bug.

## Bea: three separate faults

1. **One tap became two raises.** She tapped at 66.400. The server accepted it at 66.520 (`cmdId=6`, connection b1): price 150, gold 350, held 150. b1 dropped before the ack reached her. Her client resent the tap on b2 as `cmdId=1`, and at 71.260 the server accepted it as new: price 170. Results are remembered per connection and the client renumbers, so the repeat could not be recognised.
2. **The second raise destroyed 150 gold.** Rule 3 took the full 170 from her 350, leaving 180, and overwrote held 150 with 170. Rule 4 returns held gold only when a *different* player takes the lead. Any leader who raises again on purpose loses gold this way, so stopping duplicates does not fix it.
3. **She was committed to more than her button said.** It read "Raise to 120". Ada's raise to 130 reached the server at 66.450, just before Bea's, so `by=20` made 150.

With fault 2 fixed alone, Bea pays 170 and ends with 330. With faults 1 and 2 fixed, she pays 150 and ends with 350.

## Dov's raise

| Time | Event |
|---|---|
| 60.000 | Server opens the lot for 20 s |
| 60.320 | The message reaches Dov. His countdown starts at 20.0, already 0.320 s behind |
| 80.000 | Server closes the lot |
| 80.120 | His countdown reads 0.2. He taps, 0.120 s **after** the close |
| 80.320 | His countdown reaches 0.0 and `lot.closed` arrives |
| 80.440 | His raise reaches the server and is rejected, 0.440 s after the close |
| 80.760 | He gets the rejection |

The rejection was right under the rules: even with no delay, the tap was too late. The fault is a countdown that starts when the message arrives. Correcting it will not save every tap, because Dov's messages take 0.320 s to arrive. Anything he taps after 79.680 still misses the close.

## Checked and found fine

- **Gaps in Cy's `seq` numbers.** The missing events were private to Ada or Bea. Every `prev` in Cy's log matches the event before it.
- **Bea's snapshot, `asOf=50` while the room was at 51.** Event 51 was for Ada only. The price, leader and gold were correct.
- **Ada's and Cy's gold.** Every hold and return is correct.
- **The close.** It came exactly 20.000 s after opening, and the 170 paid matches the last price.
- **Dov's command.** It was sent once and answered in 0.640 s, so no retry was involved.

**Not shown:** Bea's countdown after she reconnected (the version 1 snapshot carries no time left), and her screen at the close.
