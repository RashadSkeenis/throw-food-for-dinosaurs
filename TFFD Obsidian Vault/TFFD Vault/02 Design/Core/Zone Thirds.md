---
tags: [design, core]
---
# Zone Thirds (built + tested Nov 22, from TFFA)
| Where food lands | Slots that can roll |
|---|---|
| Front third | Slots 1–3 |
| Middle third | Slots 1–4 |
| Back third | All 5 (Legendary-slot dino) |

- Locked slot → falls to highest unlocked. Secrets roll anywhere.
- Code: `Throw.server.lua` computes `depth` (0 front, 1 back) in `distanceToZ`, sends `zoneDepth`, sets `ZoneDepth` attribute, fires `FoodLanded(player, food, zoneId, foodName, depth)`; `Animals.Roll(zoneId, foodName, depth)` caps via `Animals.MaxSlotForDepth(depth)`.
- Tested: 3,000 Cosmic Cookie rolls per band.
- Tweak idea: show thirds on banner/ground ([[Tweaks]]).

Source: [[TFFA Numbers#Area thirds]] · Related: [[Rarity Ladder]], [[Food]]
