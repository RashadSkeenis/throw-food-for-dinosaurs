---
tags: [tech]
---
# Workflow and Tools
- **Rojo:** scripts in VS Code, synced: `Documents/Roblox Game/src/server` → ServerScriptService, `src/client` → StarterPlayerScripts, `src/shared` → ReplicatedStorage.Shared.
- Map built from a command-bar generator script.
- Project skill `tffd-studio-workflow` holds the routine (Nov 22).
- **Studio MCP** (Nov 21): Claude runs code, playtests, reads output. If Rojo drops, mirror edits with multi_edit.
- Rojo usually disconnects when a playtest stops → VS Code terminal `rojo serve` → Connect in Studio.
- **Blender MCP** (Nov 25): `"blender": {"command": "uvx", "args": ["mcp-for-blender"]}` in `claude_desktop_config.json`; add-on "Interface: MCP for Blender" in Blender 5.2; telemetry off. Only active while Blender is open.
- **Figma** for the UI revamp (Mon Dec 14).
- Saving to PC: wait a few seconds after writing before committing; check `#Source` byte size.
- **ProfileStore** (session-locked saving) on Fri Dec 4.

Related: [[Build Order]], [[Testing Notes]], [[Model Pipeline]]

## Code checking tools (installed Nov 26 ✅)
See [[Useful GitHub Resources]].
- **Selene** (linter) — catches bugs before a playtest. Config: `selene.toml` (`std = "roblox"`). Run: `selene src`.
- **StyLua** (formatter) — keeps every script in the same style. Config: `stylua.toml` (Luau, tabs, double quotes, 120 wide). Run on one file: `stylua src/server/Throw.server.lua`. Format a file only when it's being edited, so changes stay small.
- **luau-lsp** (VS Code extension "Luau Language Server" by JohnnyMorganz) — Roblox autocomplete + error underlines in VS Code. It reads `default.project.json` / Rojo's `sourcemap.json` (already in `.gitignore`).
- Installed through **Aftman**: `aftman add Kampfkarren/selene` and `aftman add JohnnyMorganz/StyLua` (adds them to `aftman.toml` at the latest version), then `aftman install`.
- **Status Nov 26:** all three installed. First `selene src`: **0 errors, 60 warnings** (style only) — tidy warnings file by file as scripts get edited.
- **Routine after every script edit:** `stylua <that file>` → `selene src` (fix errors) → Rojo sync → playtest. Same steps are in the `tffd-studio-workflow` skill.

## ✅ How to check the tools are working (Nov 27)
Run these in the **VS Code terminal** (bottom panel → Terminal tab, after `PS C:\Users\17457\Documents\Roblox Game>`). Never type commands in the code editor in the middle, because they end up inside the open file.

1. `selene --version; stylua --version` should print versions (StyLua 2.6.0 ✅, Selene ✅).
2. `selene src` and `stylua --check src` run the tools on the code.
3. **luau-lsp is not a terminal command**, so "not recognized" is normal. It runs through the VS Code extension **Luau Language Server**: check that it shows Installed in Extensions, then hover over `game` in a script and an info popup should appear.
4. The **Problems** tab and the ⊗0 ⚠0 counter in the bottom bar show code issues.

### Fixes we hit
- **"ObjectNotFound / not recognized"** for selene or stylua means the tools aren't installed yet → run `aftman install`, then restart VS Code if they still aren't found.
- **"Failed to create Aftman alias … rojo.exe … used by another process (os error 32)"** means Rojo is running and Windows locks it → `taskkill /F /IM rojo.exe`, then `aftman install`, then `rojo serve` again.
- **Rojo** links the `src/` files to Studio (needed for Claude Code edits and VS Code). Only stop it while running `aftman install`, and keep it running when working on scripts.

## ✅ How to check Claude Code is set up
Open a **second** terminal with **+** (keep Rojo running in the first one) → `claude`, then:
1. `/skills` should list **tffd-studio-workflow** and **roblox-dev-skill**. If tffd-studio-workflow is missing, ask it to do the one-time step in CLAUDE.md, then `/exit` and `claude`.
2. Ask "What are the food model hard rules?" It should answer: studs, no holes, chunky and smooth, 20–30 parts.
3. Ask "Run StyLua and Selene on src". It should run both itself.
The Chat panel on the right of VS Code is **Copilot, not Claude Code**.
