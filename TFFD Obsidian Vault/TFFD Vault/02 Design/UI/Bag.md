---
tags: [design, ui]
---
# Bag (built Nov 22, TFFA Animals menu style)
Code: `client/BagClient.client.lua`; actions in `server/Pens.server.lua`. Source: [[TFFA Screens and Menus#Animals menu]].
- **Slides in from the right**; opens from right-edge button / G / Y.
- **Look:** white cards, thick outlines, yellow header, FredokaOne, rarity-colored picture area.
- **Cards: big, 3 per row**, scrolling; spinning 3D preview (`ReplicatedStorage.DinoModels.<name>` or grey block); name, rarity tag, $X/s, green border + **IN PEN** badge. Mutation tag in 6a.
- Every dino its own card. **Sort:** $/s → Rarity → Newest.
- **Top:** "🎒 Bag n/300 · 🦕 Pen x/6", **EQUIP BEST**, **SELL COMMONS** (confirm; never pen dinos), zone tabs, search.
- Tap card → PLACE/REMOVE + SELL $X ("SURE?"); pen dinos must be removed first.
- **Sell = 20× $/s** (`SELL_MULT` in both files — keep equal).
- PenAction: `place`, `remove`, `sell`, `sellCommons`, `equipBest`.
- Named elements for tests; close = `BagUI.BagPanel.Frame.Close`.
- Dino Index book: own left-edge button later, grouped by zone, completion rewards.

Related: [[Pen]], [[Screen Layout]]
