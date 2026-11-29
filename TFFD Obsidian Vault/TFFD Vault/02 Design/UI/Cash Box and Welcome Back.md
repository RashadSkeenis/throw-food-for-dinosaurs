---
tags: [design, ui]
---
# Cash Box + Welcome Back (built Nov 22)
Code: `client/MoneyClient.client.lua` (`MoneyUI`).
- **Dino Dollars:** green bills with a side-view T-Rex head seal (boxy skull, toothy grin, angry brow — approved after rejecting rounder head + full body), "$" corners. 3D stack icon; flying single bills. Built from GUI frames (`dinoBill` / `cashStack` / `rexHead`).
- **Cash display** bottom-left, no card since Nov 24 ([[Screen Layout]]). Counts up smoothly; big gains pop + float "+$X".
- **Welcome Back popup:** yellow header, away time, amount counts up from $0 with bursting bills, pop + shake; "Offline rate 25% · up to 8h" + Nanny upgrade hint if over cap.
- **CLAIM** (after count-up) flies bills into cash; **2X · 25 R$** says "coming soon" until Dec 12.
- Server pays on join; display holds it back until CLAIM.
- Test names: `MoneyUI.CashBox` (`Power`, `Cash`, `Income`), `MoneyUI.WelcomeBack.Card.Claim` / `Claim2x`, `MoneyUI.Toast`.

Related: [[AFK and Offline Income]]
