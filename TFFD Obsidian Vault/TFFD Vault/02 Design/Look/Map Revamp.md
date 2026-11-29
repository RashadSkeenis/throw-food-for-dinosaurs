---
tags: [design, map, art]
---
# Map Revamp (BUILT Nov 25–26 — place version 75)
User's spec, Nov 25. Style = **TVA's voxel map** (TikTok @tvastudios "The map of our new Roblox game") + **CordHub's cube cherry tree**: style only, not their design. Replaces the old classic-studded map in [[Map Layout]] / [[Art Direction]].

## Style
- **Cube (voxel) style** for every detail and wall face; cubes are smooth (no studs). **Studs only on dinos.**
- **Whole map flat**, 320 wide, **32-stud checkerboard**, two shades per zone, **hard lines** between zones.
- **Walls:** straight up → one flat ledge → straight up (~230 tall) = 3 levels with the ground. **Faces are a flat two-shade checkerboard** (22-stud squares, user Nov 26 — the cube 'Minecraft' texture was removed). Thick coloured top on each step with a hanging cube lip (`Lip`).
- **Most details along the walls:** at the base (x 118–158), on the ledge (y 116) and on the wall tops (y 236). Food lands within 110 of the middle, so nothing is ever in the way.
- **Floating islands** high above each zone (2 per zone) with a little tree.
- Lighting: `ClockTime` 12.6 (sun high so neither side sits in shadow). Full lighting/sky/fog pass still on Sat Dec 5.

## Per-zone palette (face / top) and details
| # | Zone | Walls | Details |
|---|---|---|---|
| 1 | Plains | brown dirt / green grass | round trees, cherry trees, red spotted mushrooms, sunflowers, flower clumps, bushes |
| 2 | Jagged Cliffs | tan rock / pale green | rock spires, mini mountains, boulders, scrub |
| 3 | Forest | dark dirt / dark green | pines, tall pines, mossy rocks, mushrooms |
| 4 | Jungle | dark dirt / jungle green | big jungle trees, vines, bushes; 2 waterfalls |
| 5 | Desert | orange sandstone / sand | cacti, palms, dunes, dry bushes |
| 6 | Rainforest | dark dirt / bright green | rain trees, tree ferns, mossy boulders, ferns; 2 waterfalls |
| 7 | Swamp | murky dirt / olive | cypress with hanging moss, reeds, logs, lily pads on swamp water |
| 8 | Tundra | white-grey stone / orange | red/orange/yellow autumn trees, shrubs, snowy pines, snow peaks on top; lakes |
| 9 | Prehistoric Ocean | blue-grey rock / pale sand | coral (pink/orange/purple), brain coral, seaweed, sea rocks; rising bubbles |
| 10 | Glaciers | icy blue / snow | icebergs, penguins, ice spikes, snowy pines; turquoise water |
| 11 | Crystal Caves | purple rock / lilac | glowing pink/blue/violet crystals, stalagmites, cave rocks |

## Prop sizes (user, Nov 26)
Trees ~1.6–1.9× bigger than first placed (round trees ≈ 60 tall), mushrooms ×0.65, sunflowers/flowers ×0.6, reeds ×0.8, penguins ×0.8, cacti ×1.3–1.4. Ground props were nudged toward the wall so canopies stay out of the landing band.

## Where things live
- Props asset: **Model 136764450156982** "TFFD Map Props Voxel" (group 13615600), source `Documents/Roblox Game/assets/models/MapProps.blend` + `TFFD_MapProps_Voxel.glb`. Upload folder approved in Studio MCP Permissions.
- Prop library in Studio: `ServerStorage.MapPropLib` (61 models, colours fixed, base pivot at bottom centre) — clone from here to add more.
- Placed: `Map.Scenery/<nn Zone>/Props`; wall checker squares in `Map.Walls/<nn Zone>/Checker`, lips in `Map.Walls/<nn Zone>/Cubes`, end wall `Map.Walls.EndChecker`.
- Every zone has an invisible-ish `SeamFloor` under its tiles so throws never fall through tile seams (checked 11,055 landing spots).
- Old map: `ServerStorage.MapBackup_Nov25`.

## Tested Nov 25
- PERFECT throw with Throw Power 6000 → landed in Glaciers, catch reveal ran, no script errors. Test catch removed and Throw Power restored to 10 afterwards.

## Still open / ideas for tweak days
- Fireflies / sparkle particles along the path (TVA has them) — Sat Dec 5 effects day.
- Emoji for Tundra 🍂 and Glaciers 🧊 are placeholders.
- Zone distances + rarity ladder for 11 zones (zone 11 = Epic → PRIMAL like zone 10) — balance day Dec 17.
