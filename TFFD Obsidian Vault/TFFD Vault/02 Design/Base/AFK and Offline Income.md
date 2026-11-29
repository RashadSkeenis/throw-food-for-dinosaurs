---
tags: [design, base, economy]
---
# AFK / Offline Income (Dino Nanny)
| Level | Rate | Max time | Cost |
|---|---|---|---|
| 0 | 25% | 8h | — |
| 1 | 30% | 10h | $50K |
| 2 | 35% | 12h | $5M |
| 3 | 40% | 16h | $500M |
| 4 | 50% | 24h | $50B |

- Max 50% → playing always ≥2× better. Costs re-tuned Dec 17.
- Free cap 24h; **Dino Nanny 72h game pass** beyond that ([[Monetization]]).
- Server-only: save `LastSeen`; on join `earned = penIncome × rate × min(away, cap)`. Client never sends the amount.
- Idle in-game = online (full rate).

UI: [[Cash Box and Welcome Back]]
