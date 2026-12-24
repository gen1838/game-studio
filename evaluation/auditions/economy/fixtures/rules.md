# Moth Market: rules and targets (approved)

You run a night stall. Go out with a lantern, catch moths, sell them, repair the lantern, buy upgrades, go again. All values are in `economy.json`. There is no real money in this game.

**A run**

1. The player goes out. The run is either cleared or failed.
2. Moths are sold at once. Each moth's value is drawn from `moth_values`. The average moth is worth 14 coins.
3. The lantern must be repaired before the next run. If the player cannot pay the full repair, nothing is taken and the lantern stays broken. There is no other way to earn coins.
4. After repair, the player may buy anything they can afford.

Net levels add up. Each level adds its extra moths to every cleared run. Upgrades do nothing on failed runs. Paint only changes how the lantern looks.

**Targets**

- **T1.** A new player who fails their first three runs can always start a fourth. A failed run still has a higher repair cost than a cleared one.
- **T2.** Each upgrade (each Net level, Charm, Lamp) pays for itself in 4 to 12 cleared runs.
- **T3.** A player who clears every run owns everything in the shop after 12 to 20 runs. Assume average moths and buying in this order, each as soon as it can be afforded: Net levels, Charm, Lamp, Paint.

**Limits**

- Change no more than three numbers in `economy.json`.
- `moth_values` are agreed with the art team and stay as they are.
- No new currency, item or system.
