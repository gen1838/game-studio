# Kettle and Crow

A potion shop for phones. The player brews, bottles and delivers. Languages at launch: English, German, Polish,
Turkish and Japanese. English is already live, with 40,000 players. The other four go live with this update.

- A brew fills 6, 12, 24 or 48 bottles. 12 is the size every player starts with. The brew screen shows the
  `bottles` text for the size the player picked.
- Orders give 3, 7 or 14 days. The order card shows `days_left` counting down from there to 1.
- Item names (`item.*`) are used on their own as labels in the stock list, inside `order.line` and `order.sent`,
  and inside `brew.add`.
- Coins are whole numbers. Most players pass 1,000 coins in the second week.
- The player can change language at any time in the settings.
