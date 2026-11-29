---
tags: [design, core]
---
# Catch Reveal (Nov 21, TFFA-style)
Code: `client/CatchClient.client.lua` + `server/Animals.server.lua`.
1. Food lands; camera drops to ground-level close-up (backs off if blocked). Thrower's own food label hidden.
2. **Suspense ~2.6s:** food wobbles harder, heartbeat-pulse zoom, screen edges close in and dim, name fills letter by letter randomly.
3. **Reveal:** white flash, zoom out, animal pops out; name in rarity color + "$X/s · RARITY"; **NEW!** badge if first of its kind. Epic+ tints screen. Mutation/size shown after Script 6a.
4. Two hops + hearts; added to [[Bag]] immediately (saved).
5. Waits for tap (server gives up after 30s), poofs into Bag, meter returns.

**Callouts:** LUCKY! (Epic+ / any mutation) · SUPER LUCKY! (Mythic+ / Crystal+) · INSANE LUCK! (Godly+, Rainbow, Galaxy, TITAN) — also a server-wide banner naming the player (Script 7b, [[Social and Viral]]).
- Dino Index saved in player folder `Index`.
- Tunables: `SUSPENSE`; `SUSPENSE_ZOOM`, `LAND_CAM_TRIES`.
- Still spawns grey block (`makeBlock`) until real-model swap Thu Dec 3 ([[Model Pipeline]]).

Sounds: [[Sound and Effects]]
