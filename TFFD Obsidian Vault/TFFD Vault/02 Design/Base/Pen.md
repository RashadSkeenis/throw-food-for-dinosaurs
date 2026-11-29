---
tags: [design, base]
---
# Base / Pen (built Nov 22; plots + facing Nov 25)
- **6 plots, 60×60** ([[Map Layout]]); players spawn in front of their gate facing the cliff.
- **Faces the cliff (+Z):** 20-stud gate gap mid cliff-side fence; owner sign over it; **Expand Pen** left of gate, **Dino Nanny** right (seen from cliff). Fence posts every 10 studs.
- **Starts at 6; Expand +1 per buy up to 15.**
- **Expand costs:** $1K, $8K, $78K, $1.3M, $38M, $12.5B, $2.1T, $210Qd, $12.5Sx. Tune Dec 17.
- **Dinos roam freely** (`PenDino = true`; `PenClient.client.lua` wanders). Sign: "$X/s · n/6 dinos".
- Code: `Pens.server.lua` — `START_SLOTS = 6`, `MAX_SLOTS = 15`, `EXPAND_STEP = 1`, `EXPAND_COSTS`; saved `PenSlots`. Size from plot part. `outline(label, thickness)` for in-world text.
- Known issue: name tags overlap → [[Tweaks]].
- Others can look but not take (show-off).

Related: [[Bag]], [[AFK and Offline Income]], [[Pen Customization]], [[Eggs and Twist]]
