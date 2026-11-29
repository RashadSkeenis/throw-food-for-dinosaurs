---
tags: [design, ui]
---
# Screen Layout (UI tweaks #1, built Nov 24)
From [[UI References]]. FredokaOne + thick dark (INK) outlines everywhere.
- **Bottom-left stats, no box:** 💪 Throw Power (big blue), Dino Dollar stack + big green cash, "+$X/s" (orange "Place dinos in your pen!" at zero). Holder `MoneyUI.CashBox`.
- **Dark-frame square side buttons:** dark rounded frame, lighter inner rim, big icon, white outlined label.
  - **Bag button on right edge** with red count badge (`BagUI.BagButton`), label "Dinos".
  - **Music + Sounds** middle-left (`SoundUI.MusicButton` / `SfxButton`); off = greyed + red slash.
- **Throw screen:** every label has `TextOutline` UIStroke; bigger orange CLICK/TAP TO THROW, red EXIT.
- **Zone banner:** "Steal an Egg!" style; "Landed in…" under it; PenMessage toasts at y 250.
- **Pen signs:** Nanny board wood-brown, Expand green, white outlined text.
- **Full revamp with Figma Mon Dec 14** ([[Schedule]]).

Related: [[Bag]], [[Cash Box and Welcome Back]], [[Art Direction]]
