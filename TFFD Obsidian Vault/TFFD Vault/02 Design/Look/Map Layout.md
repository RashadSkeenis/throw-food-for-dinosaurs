---
tags: [design, map]
---
# Map Layout (rebuilt Nov 25 — see [[Map Revamp]])
- Raised plateau (~20 studs) holds the hub, plots and throwing strip (unchanged): **6 plots** `Map.Plots.Plot1..6`, 60×60, pens face the cliff ([[Pen]]). Hub behind: Food Shop (left), Training (right).
- **Throwing strip is now 320 wide** (x −160..160), matching the field. The new field walls block the cliff edge beside it, so the void can't be seen from the lobby.
- **Field:** 320 wide (x −160..160), **flat**, ground top at y = 1. Short runway z 60–100, then 11 zones back to back with **hard lines**:

| # | Zone | z range | Length |
|---|---|---|---|
| 1 | Plains | 100–500 | 400 |
| 2 | Jagged Cliffs | 500–940 | 440 |
| 3 | Forest | 940–1420 | 480 |
| 4 | Jungle | 1420–1940 | 520 |
| 5 | Desert | 1940–2500 | 560 |
| 6 | Rainforest | 2500–3100 | 600 |
| 7 | Swamp | 3100–3740 | 640 |
| 8 | Tundra | 3740–4420 | 680 |
| 9 | Prehistoric Ocean | 4420–5140 | 720 |
| 10 | Glaciers | 5140–5900 | 760 |
| 11 | Crystal Caves | 5900–6700 | 800 |

- End wall at z 6700 (move it back when Volcano / Dino Galaxy are added).
- **Ground:** `Map.Ground/<nn Zone>` — 32-stud checkerboard tiles, two shades per zone, SmoothPlastic.
- **Walls:** `Map.Walls/<nn Zone>` per side: `WallLow` (110 tall, from x ±160 out to ±420) → `Ledge` (34 deep) → `WallHigh` (up to y ≈ 230) → `WallTop`; plus `Rocks` (chunky blocks on the faces). `Map.Walls.EndWall`, `Map.Walls.EdgeBarrier` (320 wide).
- **Scenery:** `Map.Scenery/<nn Zone>` — waterfalls (Jungle, Rainforest), swamp water, Tundra lakes, Glacier water, ocean bubbles; Blender props go here too. Throw scripts ignore `Scenery` when finding the ground.
- **Zone markers:** `Map.Zones.Zone1..11`, 320 wide, attributes ZoneId / ZoneName / MinDistance / MaxDistance (0,100,300,700,1200,1800,2500,3300,4200,5200,6300,7500).
- Food lands at most **110 studs** from the middle (`LAND_HALF_WIDTH` in Throw) so it never lands inside edge scenery.
- Old map backed up in `ServerStorage.MapBackup_Nov25`.
- `Workspace.StreamingEnabled = false`.

Related: [[Zones]], [[Map Revamp]], [[Art Direction]]
