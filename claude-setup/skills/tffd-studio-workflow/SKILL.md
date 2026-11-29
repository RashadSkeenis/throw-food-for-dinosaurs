---
name: "tffd-studio-workflow"
description: "Use for any work on the Roblox game Throw Food For Dinosaurs: editing its scripts, syncing with Rojo, playtesting in Studio, and updating its design doc and schedule."
---

# Throw Food For Dinosaurs (TFFD): how to work on the project

## Read first
- The design lives in the Obsidian vault in this folder: `TFFD Obsidian Vault/TFFD Vault/00 Home.md` links to every note. Go by `01 Project/Pick Up Here Next Session.md` for what's next.
- TFFA research (the game this is inspired by) is in the vault's `04 TFFA Research/` notes.
- Day-by-day schedule sheet: https://claude.ai/artifact/3ua28FqdiDUZWMEhTEem91 (columns Day, Task, Status [Done/Next/To do], Done when). Copy in `01 Project/Schedule.md`.

## Talking to the user
- The user has no scripting experience. Use plain words and short numbered steps, one action per step, and say exactly what to click or type and where it is on screen.
- Give the whole list of steps at once, not a few at a time. Do clicks and edits yourself whenever the tools allow it, instead of asking the user to.
- When a step fails, say what you see and give the single next thing to try.

## Where things are
- Place: "Throw food for Dinosaurs", placeId 121981008113618.
- Scripts on the user's PC: `C:\Users\17457\Documents\Roblox Game\src`, synced by Rojo (port 34872):
  - `src/server` → ServerScriptService.Server
  - `src/client` → StarterPlayerScripts.Client
  - `src/shared` → ReplicatedStorage.Shared
- Main files:
  - `server/DataSave.server.lua`: saving
  - `server/Throw.server.lua` + `client/ThrowClient.client.lua`: meter, flight, camera
  - `server/Animals.server.lua` + `client/CatchClient.client.lua`: catch reveal, Bag
  - `shared/Animals.luau`: rarities, zones, food odds, Roll, Income, FormatMoney
  - `server/Pens.server.lua` + `client/MoneyClient.client.lua` + `client/PenClient.client.lua` + `shared/PenStyles.luau`: pens, income, Welcome Back popup, roaming
- Map (rebuilt Nov 25–26, see vault `02 Design/Look/Map Layout.md` + `Map Revamp.md`): `Map.Plots.Plot1–6`, `Map.Zones.Zone1..11` markers (attributes ZoneName, MinDistance, MaxDistance), `Map.Ground`, `Map.Walls`, `Map.Scenery`. Prop library: `ServerStorage.MapPropLib`. Old map: `ServerStorage.MapBackup_Nov25`. Pens are built into `workspace.Pens`.
- Blender (via the blender MCP, only while Blender is open): `assets/models/MapProps.blend`, `BabyTRex.blend`. Uploads: Open Cloud `/assets/v1/assets` as group 13615600; imported MeshParts lose colours and can come in rotated a few degrees — fix both.

## Editing scripts
1. Edit the files in `src/` directly (you're running on the user's PC).
2. Make sure Rojo is running so the edit reaches Studio.
3. Check that Studio has the new version: with the Roblox Studio connection (`list_roblox_studios` for the id), run `execute_luau` to read the script's `Source` length or a line you changed.
4. If Studio still has the old version, Rojo isn't connected. Either ask the user to restart it (below), or apply the same edit in Studio with `multi_edit` so the PC file and Studio match.

### Restarting Rojo (user steps)
1. Open VS Code with the Roblox Game folder open.
2. Open the terminal (Terminal menu → New Terminal) and type `rojo serve`, then press Enter.
3. In Studio, open the Rojo plugin panel and click Connect.

Rojo often disconnects when a playtest stops, so check the connection after every playtest.

## Checking code (Selene, StyLua, luau-lsp — installed Nov 26)
Tools are installed with Aftman (`aftman.toml`); configs are `selene.toml` (`std = "roblox"`) and `stylua.toml` (Luau, tabs, double quotes, 120 wide). luau-lsp runs inside VS Code for the user.
1. After editing a script, format **only the files you changed**: `stylua src/server/Throw.server.lua` (never `stylua src` on everything — it would rewrite every file at once).
2. Run `selene src`. Fix every **error** before playtesting. Warnings: fix the ones in files you touched; don't chase the rest (60 warnings at install on Nov 26, 0 errors).
3. Then let Rojo sync and playtest as below.
If a tool is missing, run `aftman install` (answer `y` to the trust prompt).

## Playtesting
1. Start with `start_stop_play`, then read errors with `get_console_output`. If Studio is already in Play mode, the user may be playtesting: read from it, and stop it only when you need to.
   - Click UI by its instance path with `user_mouse_input` (screen coordinates from screenshots don't line up). Give buttons a `Name` in code so they can be clicked by path.
2. Look at the screen with `screen_capture`. Use `execute_luau` to check attributes, folders and values.
3. Stop the playtest and re-check that Rojo is still connected.
4. If you change test-account data (cash, Throw Power) during a test, put it back afterwards and tell the user.

## Rules that must not change without the user saying so
- Keep `Workspace.StreamingEnabled = false`. With it on, zones past about 1,000 studs never load for players.
- Throw distance = Throw Power × meter number ÷ 20. The user turned down a softer version on Nov 22.
- The server decides everything that matters: rolls, cash, offline earnings, purchases. The client only shows things and sends requests.
- Player interaction is show-off only: no stealing or trading at launch.
- Avoid Jurassic Park names and designs. Close copies of TFFA's UI are fine where the user asked for them (for example the Bag), but the user doesn't want to match TFFA exactly.

## After finishing a task
1. Update the relevant vault notes plus `01 Project/Pick Up Here Next Session.md`, keeping every line that's still true.
2. Update `01 Project/Schedule.md` and tell the user which sheet rows to set to Done / Next (the sheet is on claude.ai).
3. Tell the user in two or three plain sentences what changed and what's next.