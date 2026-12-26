# Server rules for a lot

1. A raise is accepted if the server receives it before the lot closes and the player can afford the new price.
2. The new price is the current price plus `by`. The player who raised becomes the leader. A leader may raise again to scare others off.
3. The leader's gold is held: the new price is taken from `gold` and `held` is set to it.
4. When a different player takes the lead, the old leader's held gold goes back to their `gold` and their `held` becomes 0.
5. A lot closes `durationMs` after it opened, on the server's clock. The leader pays the held gold and wins the lot.

Gold only leaves the game when a lot is paid for. A match has 12 lots and lasts about 6 minutes. A player may reconnect at any time during the match.
