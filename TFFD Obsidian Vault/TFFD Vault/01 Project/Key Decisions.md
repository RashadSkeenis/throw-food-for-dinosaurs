---
tags: [project, decisions]
---
# Key Decisions
- **Scripting experience:** none → every script delivered copy-paste with Studio steps.
- **Launch:** 10 zones at release, 2 held for the first update ([[Zones]]). Target ~Dec 19–20 (start of school winter break).
- **Player interaction:** show-off only. No trading. **Stealing cut Nov 20** (may return post-launch).
- **Art:** cute / chunky, kid-friendly. Dinos are blocky with real Roblox studs — **approved Nov 25** → [[Dino Model Style]].
- **Map (Nov 20):** classic Roblox studded parts, blocky trees/rocks, no smooth terrain → [[Map Layout]].
- ~~**Models (Nov 25):** built by Claude in Studio from Parts, saved in `ReplicatedStorage.DinoModels`. Blender = backup + animations~~ → **CHANGED Nov 27 (user): every 3D model must be made with the Blender MCP.** Shape in Blender, then **studs added in Studio** (block layout rebuilt as real studded Parts) → [[Model Pipeline]].
- **Server size: 6 players (Nov 25, was 8)** → 6 plots of 60×60. Must be set to 6 in place settings (was 50).
- **Devices:** PC, mobile, console equally from day one → [[Controls]].
- **AFK income** at reduced rate → [[AFK and Offline Income]].
- **No walking into zones:** players stay on the raised hub.
- **Inventory first:** every catch goes to the [[Bag]]; you choose to place it in the [[Pen]].
- **Throwing v3 (Nov 20):** anywhere along cliff, 1–20 meter, lobbed arc, chase cam → [[Throwing]]. New animation Sat Dec 5 (Blender).
- **Rarity ladder (Nov 21):** 8 tiers up to PRIMAL → [[Rarity Ladder]].
- **Catch reveal (Nov 21):** TFFA-style surprise → [[Catch Reveal]].
- **StreamingEnabled = false** (far zones didn't load). Keep it off.
- **Customizable pens:** set spots at launch → [[Pen Customization]].
- **Foundation first, polish later (Nov 22):** build every system; looks/numbers are drafts. Changes go to [[Tweaks]].
- **Endgame WAY slower (Nov 22):** fast start, each step costs much more → [[Income]].
- **Follow the schedule strictly (Nov 24):** no tasks that aren't on [[Schedule]].
- **Foods (Nov 27):** food #1 is **Orange** (Leaf scrapped), food #3 is **Baguette** (was Bread). Food models = blocky studded Parts like the dinos, simple effects on fancy foods now, same thrown size → [[Food]].

## TFFA-informed changes (Nov 22)
Taken from [[TFFA Lessons for TFFD]] — take what fits, don't copy exactly:
- Pen starts at 6, +1 per Expand up to 15 ✅
- Pen dinos roam freely ✅
- Bag follows TFFA's Animals menu ✅
- Cash box + Welcome Back redesign ✅
- [[Zone Thirds]] rule ✅
- Throw distance math stays (Power × number ÷ 20); softer version turned down
- Steeper economy: ×20 income per zone, food ×25 per step
- [[Mutations and Sizes]] reworked TFFA-style
- Odds button (Script 6a), codes at launch, server banners, Meteor Shower (Update 1)
- ProfileStore on Fri Dec 4
