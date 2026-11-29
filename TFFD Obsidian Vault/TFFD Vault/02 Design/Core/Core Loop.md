---
tags: [design, core]
---
# Core Loop (~30 sec)
Throw food from the cliff → lands in a zone → suspense → animal pops out on the food → hops + hearts → tap → *poof* into [[Bag]] → place in [[Pen]] → pen dinos roam and earn $/sec → buy better [[Food]] or train Throw Power → throw farther → rarer animals.

- **Throw Power × meter number** → distance → which ZONE ([[Throwing]], [[Zones]])
- **Where in the zone** → which rarity slots can roll ([[Zone Thirds]])
- **Food tier** → RARITY odds ([[Food]])
- All animals eat the same food.
- Players never walk into zones: invisible edge barrier (collision groups `EdgeBarrier` / `Food` don't collide).
- Only pen dinos earn; Bag dinos are stored.
