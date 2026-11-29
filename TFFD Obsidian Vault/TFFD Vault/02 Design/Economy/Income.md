---
tags: [design, economy]
---
# Income (updated Nov 22)
- Base $/sec: Common 1 · Uncommon 3 · Rare 10 · Epic 40 · Legendary 150 · Mythic 600 · Godly 2,500 · PRIMAL 10,000.
- **×20 per zone** (Zone N = base × 20^(N−1)); was ×5. Zone 10 PRIMAL ≈ $5.1 quadrillion/s.
- "Fast early, WAY slower later": costs grow faster than income (each next [[Food]], pen spot, station, zone jumps more).
- [[Mutations and Sizes]] multiply on top.

## Built in `shared/Animals.luau`
- `ZoneMultiplier = 20`
- Zone edges 0/100/300/700/1200/1800/2500/3300/4200/5200 (zone 10 ends 6300); unlock by Throw Power only.
- Training stations: Rock (free, 1), Boulder ($2K, 3), Dino Skull ($850M, 9), Meteor ($2.8T, 27), `XpPerPower` per band.
- `Animals.FormatMoney`: K/M/B/T/Qd/Qn/Sx/Sp.

## Simulated pacing
Zone 2 ≈ 3 min · zone 3 ≈ 19 min · zone 4 ≈ 1 h · zone 6 ≈ 5 h · zone 10 ≈ 37 h (≈ 2–3 weeks regular play — target).

Balance pass Dec 17; turn into a "balance check" skill. Compare [[TFFA Numbers]].
