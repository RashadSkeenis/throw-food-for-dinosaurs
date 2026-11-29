---
tags: [design, content]
---
# Mutations + Sizes (reworked Nov 22, TFFA-style)
Two separate rolls after rarity. One color max; **stack by adding** (Rainbow 20× + Huge 3× = 22×). Built in Script 6a (Mon Nov 30).

## Color (~20% total)
| Mutation | Chance | Mult | Look |
|---|---|---|---|
| none | ~79.5% | 1× | normal |
| Gold | 13% | 1.5× | sparkly gold |
| Amber | 4% | 3× | see-through orange, fossil glow |
| Lava | 2% | 5× | dark rock, glowing cracks |
| Crystal | 1% | 10× | shiny blue-white |
| Rainbow | 0.5% | 20× | animated rainbow |
| Galaxy | 0.05% (Lucky/events) | 50× | starry + sparkles |

## Size
| Size | Chance | Mult |
|---|---|---|
| Normal | ~88% | 1× |
| Big | 8% | 1.5× |
| Huge | 3% | 3× |
| Giant | 0.8% | 5× |
| Colossal | 0.18% | 10× |
| TITAN | 0.02% | 25× |

- Sizes only go up. Shown on pen dino, [[Bag]] card and [[Catch Reveal]].
- Lucky Throw shifts odds toward Lava/Crystal/Rainbow; listed in Odds panel ([[Throwing]]).
- `incomeOf`, `entryIncome`, `penIncome` and sell value must include the multiplier.

Compare: [[TFFA Numbers#Mutations]]
