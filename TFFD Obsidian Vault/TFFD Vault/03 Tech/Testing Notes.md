---
tags: [tech, testing]
---
# Testing Notes
- Test the throw screen without walking: from Server side, `PivotTo` character to `CFrame.new(0, ThrowingArea top + 3, ThrowingArea edge Z − 5)` facing zones; click `ThrowGui.ThrowButton` by path.
- **User often plays during a running playtest.** Test cash/items can get spent — undo test changes right after and check nothing was spent.
- **User's save reset Nov 22** (by request). Backup in DataStore `PlayerData_Backups`, key `u_169372067_2026-11-22` (22 dinos, ~$404K, Power 1500, Nanny 1). Account JonnyCage214 (169372067). Leave the 3 other saves in `PlayerData_v1` alone.
- Studio blocks DataStore writes from Edit mode — do them Server-side during a playtest.
- Test copy `TRexPreview1` in Plot1 → delete once seen.
