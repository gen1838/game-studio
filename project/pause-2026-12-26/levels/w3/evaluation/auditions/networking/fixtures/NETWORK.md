# Measurements from test players

- The server sends a snapshot of the whole room to every client on every tick.
- A snapshot is 12 bytes, plus 24 bytes for each player in the room. This is the message itself, without network headers.
- Snapshots arrive up to 40 ms later than their usual spacing (95th percentile).
- Round trip time: 60 ms median, 180 ms at the 95th percentile.
- On phones, sockets drop about twice an hour. The client reconnects within two seconds. The server often notices the old socket is gone only 10 to 20 seconds later.
